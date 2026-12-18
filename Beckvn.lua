-- Avatar Studio v18 • Local avatar studio for Roblox. UI, appearance and graphics are client-only.
local Players=game:GetService("Players")
-- The same source can also run as a Studio-only Script in ServerScriptService.
-- No server endpoint is installed in published experiences.
local function studioAppearance()
	local service=game:GetService("RunService")
	if not service.IsStudio or not service:IsStudio() then return end
	local storage=game:GetService("ReplicatedStorage")
	local key="BEXO18StudioAppearance"
	local fields={"Shirt","Pants","GraphicTShirt","Face","Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg",
		"HeightScale","WidthScale","DepthScale","BodyTypeScale","ProportionScale","HeadScale",
		"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor",
		"IdleAnimation","WalkAnimation","RunAnimation","JumpAnimation","FallAnimation","SwimAnimation","ClimbAnimation","MoodAnimation"}
	if service:IsServer() then
		if storage:FindFirstChild(key) then return end
		local endpoint=Instance.new("RemoteFunction")
		endpoint.Name=key
		local sessions={}
		Players.PlayerRemoving:Connect(function(user) sessions[user]=nil end)
		endpoint.OnServerInvoke=function(user,char,data)
			if not char or user.Character~=char then return false end
			local hum=char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health<=0 or not user:HasAppearanceLoaded() then return false end
			local state=sessions[user]
			if not state or state.actor~=hum then
				state={actor=hum,base=hum:GetAppliedDescription()}
				sessions[user]=state
			end
			if state.busy then return false end
			state.busy=true
			local d=state.base:Clone()
			local ok,err=pcall(function()
				if data then
					assert(type(data)=="table" and type(data.parts)=="table" and #data.parts<=64)
					for _,k in ipairs(fields) do
						local v=data[k]
						assert(typeof(v)==typeof(d[k]) and (type(v)~="number" or (v>=0 and v<2^53)))
						d[k]=v
					end
					d:SetAccessories(data.parts,true)
				end
				hum:ApplyDescriptionResetAsync(d)
			end)
			d:Destroy()
			state.busy=false
			if not ok then warn("BEXO Studio",err) end
			if ok and not data then sessions[user]=nil state.base:Destroy() end
			return ok
		end
		endpoint.Parent=storage
		return
	end
	return function(char,d)
		local remote=storage:FindFirstChild(key)
		if not remote then return nil end
		local data
		if d then
			data={parts=d:GetAccessories(true)}
			for _,k in ipairs(fields) do data[k]=d[k] end
		end
		return remote:InvokeServer(char,data)
	end
end
local studioApply=studioAppearance()
if not Players.LocalPlayer then return end
local player=Players.LocalPlayer
local parent=player:WaitForChild("PlayerGui")
local lighting=game:GetService("Lighting")
local run=game:GetService("RunService")
do
	local old=parent:FindFirstChild("MobileFPSPanel")
	if old then
		local panel=old:FindFirstChild("Wardrobe")
		local sheets=panel and panel:FindFirstChild("SheetLayer")
		if not (old:IsA("ScreenGui") and old:FindFirstChild("Open") and sheets
			and sheets:FindFirstChild("AvatarTools") and sheets:FindFirstChild("OutfitCode")) then
			warn("Hãy đóng MobileFPS / Avatar Studio trước khi mở lại.")
			return
		end
		-- Let the previous B18 Destroying handler release its character and render bindings.
		old:Destroy()
		if run.Heartbeat.Wait then run.Heartbeat:Wait() end
		if parent:FindFirstChild("MobileFPSPanel") then return end
	end
end
local rgb=Color3.fromRGB
local bg,slate,tile,ink,muted=rgb(220,219,225),rgb(245,245,246),rgb(241,241,245),rgb(28,27,34),rgb(75,74,84)
local accent,lilac,mint,red=rgb(38,37,45),rgb(83,80,94),rgb(39,95,76),rgb(146,38,51)
-- Glass uses static, local UI surfaces. No scene blur, animation loop or screen capture.
local glass={white=rgb(255,255,255),effects={},mode=1,light=false,low=0,high=0}
-- Presentation preferences belong to this panel and never change the world or the avatar.
glass.dark=false
glass.english=false
glass.strings={}
glass.colors={}
glass.gradients={}
glass.palette={}
glass.en={
	["Dừng"]="Stop", ["Ghim Emote"]="Pin Emote", ["Bỏ ghim"]="Unpin",
	["Xóa bộ?"]="Delete?",
	["Cài đặt"]="Settings",
	["Studio Mix"]="Studio Mix",
	["v18  ·  Tủ đồ"]="v18  ·  Closet",
	["Xem toàn thân, lưu bản phối và mặc lại từ Tủ đồ."]="Full-body views, saved outfits and one-tap changes.",
	["Đang phối"]="Current look",
	["Bộ đã lưu"]="Saved looks",
	["Bản phối gần nhất"]="Last look",
	["Bộ đồ"]="Outfit",
	["Đặt tên bộ đồ"]="Name your outfit",
	["Đang lưu"]="Saving",
	["Lưu"]="Save",
	["Đang dựng"]="Loading",
	["Xem bộ"]="View look",
	["Gốc"]="Original",
	["Đã ghim"]="Pinned",
	["Ghim"]="Pin",
	["Lưu bộ đầu tiên từ Catalog."]="Save your first outfit from Catalog.",
	["Mặc lại"]="Wear",
	["Đồ đang mặc"]="Wearing",
	["Tên & mã"]="Edit & code",
	["Giữ mã để mặc lại."]="Keep this code to wear it again.",
	["Chưa lưu"]="Not saved",
	["Thử lại"]="Retry",
	["Chọn một bộ để mặc lại."]="Choose a look to wear.",

	["Cộng đồng"]="Community",
	["Phối sẵn"]="Styled",
	["Xem gốc"]="Original",
	["Xem mới"]="Try-on",
	["Bản gốc"]="Original",
	["Giao diện  ·  Cân bằng"]="Glass  ·  Balanced",
	["Giao diện  ·  Ultra"]="Glass  ·  Ultra",
	["Avatar Studio"]="Avatar Studio",
	["Mã trang phục"]="Outfit codes",
	["Avatar Studio v18  ·  Có gì mới?"]="Avatar Studio v18  ·  What's new?",
	["Mã bộ"]="Codes",
	["Tên bộ đồ"]="Outfit name",
	["Đổi tên"]="Rename",
	["Nhập bộ"]="Import",
	["Chọn mã để sao chép"]="Select code to copy",
	["Xóa"]="Clear",
	["Phòng thử thời trang cá nhân cho Roblox."]="A personal fitting room for Roblox.",
	["v17  ·  Cộng đồng"]="v17  ·  Community",
	["Bộ phối sẵn, mã chia sẻ, so sánh 3D và tùy chỉnh kính."]="Styled outfits, sharing codes, 3D comparison and glass settings.",
	["v16  ·  Giao diện"]="v16  ·  Interface",
	["Giao diện sáng và tối. Tiếng Việt và English."]="Light and dark themes. Vietnamese and English.",
	["v15  ·  Phòng thử"]="v15  ·  Fitting room",
	["Xem thử trong không gian 3D riêng."]="Preview in a separate 3D space.",
	["Lưu trên thiết bị. Dán mã để nhập một bộ mới."]="Stored on device. Paste a code to import another look.",
	["Lưu trong phiên. Giữ mã để dùng lại sau."]="Session only. Keep the code to use this look later.",
	["Không thể tạo mã cho bộ này."]="Unable to encode this outfit.",
	["Tên cần từ 1 đến 32 ký tự."]="Use 1–32 characters.",
	["Đã đổi tên."]="Renamed.",
	["Mã không hợp lệ. Hãy dán đủ mã BH17."]="Invalid code. Paste the entire BH17 code.",
	["Đã nhập vào Tủ đồ."]="Imported into your closet.",
	["Mặc hoặc chọn một bộ đã lưu trước."]="Wear or select a saved look first.",
	["Chọn Sao chép trên bàn phím."]="Choose Copy on your keyboard.",
	["Gần đây & gợi ý"]="Recent & suggested",
	["Bộ đã lưu trên thiết bị. Lịch sử thử đồ chỉ có trong phiên."]="Looks saved on device. Try-on history lasts for this session.",
	["Giảm lag"]="Performance",
	["Khác"]="More",
	["Tất cả"]="All",
	["Bộ skin"]="Bundles",
	["Áo"]="Tops",
	["Quần"]="Pants",
	["Khoác"]="Layers",
	["Váy"]="Dresses",
	["Giày"]="Shoes",
	["Tóc"]="Hair",
	["Mũ"]="Hats",
	["Mặt"]="Face",
	["Cổ"]="Neck",
	["Vai"]="Shoulder",
	["Lưng"]="Back",
	["Trước"]="Front",
	["Eo"]="Waist",
	["Đầu"]="Heads",
	["Đầu động"]="Dynamic heads",
	["Áo 3D"]="3D tops",
	["Quần 3D"]="3D pants",
	["Áo in"]="T-shirts",
	["Áo 2D"]="2D tops",
	["Quần 2D"]="2D pants",
	["Mày, mi"]="Brows & lashes",
	["Mặt 2D"]="2D faces",
	["Động tác"]="Moves",
	["Cơ thể"]="Body",
	["Thân"]="Torso",
	["Miễn phí"]="Free",
	["Mắt"]="Eyes",
	["Môi"]="Lips",
	["Nền mặt"]="Foundation",
	["Trang phục"]="Clothing",
	["Phụ kiện"]="Accessories",
	["Áo len"]="Sweaters",
	["Áo khoác"]="Jackets",
	["Quần đùi"]="Shorts",
	["Áo thun 3D"]="3D T-shirts",
	["Lông mày"]="Eyebrows",
	["Lông mi"]="Eyelashes",
	["Phụ kiện mặt"]="Face items",
	["Giày lẻ"]="Single shoes",
	["Tay & chân"]="Limbs",
	["Áo Classic"]="Classic shirt",
	["Quần Classic"]="Classic pants",
	["Quần ngắn"]="Shorts",
	["Gói chuyển động"]="Animation pack",
	["Biểu cảm"]="Emote",
	["Giày trái"]="Left shoe",
	["Giày phải"]="Right shoe",
	["Trang điểm"]="Makeup",
	["Trang điểm mắt"]="Eye makeup",
	["Son môi"]="Lipstick",
	["Đứng"]="Idle",
	["Đi bộ"]="Walk",
	["Chạy"]="Run",
	["Nhảy"]="Jump",
	["Rơi"]="Fall",
	["Bơi"]="Swim",
	["Leo"]="Climb",
	["Tay phải"]="Right arm",
	["Tay trái"]="Left arm",
	["Chân trái"]="Left leg",
	["Chân phải"]="Right leg",
	["Ngừng bán"]="Off sale",
	["Trong gói"]="In bundle",
	["Avatar công khai"]="Public avatar",
	["Bộ Roblox"]="Roblox outfit",
	["Chưa có giá"]="No price",
	["Tách bộ"]="Unpack",
	["Mặc ngay"]="Try on",
	["Ngẫu nhiên"]="Random",
	["ĐANG CHỌN"]="SELECTED",
	["Máy chủ"]="Server",
	["Tủ đồ"]="Closet",
	["Tên, ID, @user"]="Name, ID, @user",
	["Tên hoặc @username"]="Name or @username",
	["Bộ lọc"]="Filters",
	["Đề xuất"]="Recommended",
	["Bán chạy"]="Top sellers",
	["Mới"]="New",
	["Giá thấp"]="Price ↑",
	["Yêu thích nhất"]="Most liked",
	["Giá cao"]="Price ↓",
	["Có sẵn"]="Featured",
	["Đã lưu"]="Saved",
	["Đã thử"]="Recent",
	["Đang mặc"]="Wearing",
	["Xem thêm"]="Load more",
	["Bộ lọc và danh mục"]="Filters & categories",
	["SẮP XẾP"]="SORT BY",
	["NGUỒN KẾT QUẢ"]="SOURCES",
	["KHÁM PHÁ"]="EXPLORE",
	["ÁO QUẦN"]="CLOTHING",
	["ĐẦU & KHUÔN MẶT"]="HEAD & FACE",
	["PHỤ KIỆN"]="ACCESSORIES",
	["CHUYỂN ĐỘNG & CƠ THỂ"]="MOTION & BODY",
	["Đồ ngừng bán"]="Off-sale items",
	["Kho dự phòng"]="Offline catalog",
	["Tương tự"]="Similar",
	["Đặt lại"]="Reset",
	["Trở lại"]="Back",
	["Bật giảm lag"]="Enable",
	["CHI TIẾT MUỐN GIẢM"]="REDUCE",
	["Bóng đổ"]="Shadows",
	["Hiệu ứng"]="Effects",
	["Trang trí"]="Details",
	["Tự giảm viền sáng khi FPS thấp. Giữ chất liệu avatar."]="Reduce highlights at low FPS. Keep avatar materials.",
	["Giảm viền sáng, giữ chuyển động và chất liệu."]="Fewer highlights. Motion and materials stay on.",
	["Hiệu ứng kính tĩnh, giữ nguyên chất liệu avatar."]="Static glass. Avatar materials stay on.",
	["Giao diện  ·  Tự động"]="Glass  ·  Auto",
	["Giao diện  ·  Nhẹ"]="Glass  ·  Lite",
	["Giao diện  ·  Kính"]="Glass  ·  Full",
	["Dáng tĩnh"]="Still",
	["Dáng tự động"]="Auto pose",
	["Ẩn menu để chụp ảnh"]="Hide menu for photo",
	["Ẩn trong 10s"]="Hide for 10s",
	["Ẩn trong 20s"]="Hide for 20s",
	["Ẩn trong 5s"]="Hide for 5s",
	["Đặt lại nút"]="Reset button",
	["Đóng Studio"]="Close Studio",
	["Lưu bộ"]="Save look",
	["Về gốc"]="Reset",
	["Chỉ hiển thị trên máy bạn. Giá có sẵn là giá tham khảo. Không phát sinh giao dịch."]="Local preview only. Prices are estimates. No purchases.",
	["Không dựng được mẫu R15 · Thử lại"]="Could not load R15. Try again.",
	["Roblox chưa trả về bộ này · Thử lại"]="Outfit unavailable. Try again.",
	["Đang tải…"]="Loading…",
	["Thử lại"]="Retry",
	["Xóa bộ lọc"]="Clear filters",
	["Xem tất cả"]="Show all",
	["Mở Catalog"]="Open catalog",
	["DỰ PHÒNG"]="OFFLINE",
	["MÁY CHỦ"]="SERVER",
	["Chưa có kết quả"]="No results",
	["Người chơi"]="Player",
	["Bộ trang phục"]="Outfit",
	["Tháo"]="Remove",
	["Sao chép"]="Copy",
	["Phát thử"]="Play",
	["Chưa có mẫu để chọn."]="Nothing to select yet.",
	["Roblox chưa phát được động tác này."]="Cannot play this animation yet.",
	["Chưa có người chơi khác trong máy chủ."]="No other players in this server.",
	["Không tìm thấy người chơi."]="No players found.",
	["Không có người chơi phù hợp."]="No matching players.",
	["Phòng thử 3D"]="3D fitting room",
	["Quay lại"]="Back",
	["Cận mặt"]="Face",
	["Toàn thân"]="Full body",
	["Kéo để xoay · Chạm tên dáng để đổi"]="Drag to rotate · Tap the pose to switch",
	["Kéo để xoay · Đang tải chuyển động"]="Drag to rotate · Loading animation",
	["Đang dựng mẫu 3D…"]="Loading 3D model…",
	["Chạm để tải lại"]="Tap to retry",
	["Thử món"]="Preview",
	["Kính"]="Glasses",
	["Hiển thị nhân vật"]="Avatar rendering",
	["Mặc bộ này"]="Wear look",
	["Bộ hiện tại"]="Current",
	["Đang tải"]="Loading",
	["Phòng thử"]="Fitting room",
	["Tùy biến"]="Custom",
	["Chuẩn bị mẫu"]="Prepare model",
	["Đọc dáng"]="Read pose",
	["Đặt mẫu"]="Position model",
	["Đồng bộ góc nhìn"]="Match view",
	["Đồng bộ"]="Sync",
	["Đã trở về nhân vật gốc."]="Original avatar restored.",
	["Đã về trang phục gốc."]="Original outfit restored.",
	["Chờ nhân vật xuất hiện."]="Waiting for your avatar.",
	["Phối đồ"]="Styling",
	["Kiểm tra dáng R15"]="R15 check",
	["Tạo trang phục"]="Build outfit",
	["Hiển thị"]="Display",
	["Đã tháo món cuối cùng."]="Last item removed.",
	["Hiển thị trực tiếp trên nhân vật gốc."]="Shown directly on your avatar.",
	["Một số khớp dùng dáng gốc."]="Some joints use the original pose.",
	["Đã đồng bộ dáng."]="Pose synced.",
	["Thiếu khớp chuẩn. Hiển thị dáng tĩnh."]="Missing joints. Showing a still pose.",
	["Đã sao chép"]="Copied",
	["Đã mặc"]="Wearing",
	["Đã tháo"]="Removed",
	["Chưa phát được động tác · Giữ dáng gốc"]="Animation unavailable · Original pose kept",
	["Thử emote khi đứng yên"]="Stand still to preview this emote",
	["Đã đổi đầu · Chọn Bộ skin để đổi thân"]="Head changed · Choose Bundles for bodies",
	["Giữ dáng đứng để chụp ảnh."]="Hold still for photos.",
	["Tự chọn dáng theo nhân vật."]="Follow the avatar’s pose.",
	["Chưa có mẫu nào."]="No items yet.",
	["Dùng dấu trang trên ảnh để lưu bộ bạn thích trong phiên này."]="Bookmark an item to save it for this session.",
	["Chọn một món trong Catalog để bắt đầu phối đồ."]="Choose an item in Catalog to start styling.",
	["Những bộ đã mặc thử sẽ xuất hiện tại đây."]="Looks you try will appear here.",
	["Đã trở lại Catalog."]="Back to Catalog.",
	["Đang đọc các món trong bộ…"]="Loading bundle contents…",
	["Roblox chưa trả về các món có thể thử riêng."]="No separate items available yet.",
	["Đã lọc"]="Filtered",
	["Bấm Trở lại trước khi tìm gợi ý khác."]="Go back to see more suggestions.",
	["Chọn một món hoặc một bộ từ Catalog trước."]="Select an item or bundle first.",
	["Đang tìm món tương tự…"]="Finding similar items…",
	["Gợi ý"]="Suggestions",
	["Roblox chưa gợi ý thêm cho món này."]="No more suggestions for this item.",
	["Thử từ khóa khác hoặc đổi danh mục."]="Try another search or category.",
	["Chạm kính lúp để thử lại."]="Tap search to retry.",
	["Catalog bận · Bấm Tìm để thử lại"]="Catalog busy · Tap search to retry",
	["Catalog chưa phản hồi · Thử lại để tải tiếp"]="Catalog unavailable · Retry to load more",
	["Chụp ảnh & cài đặt"]="Photos & settings",
	["Không có kết quả. Thử từ khóa khác."]="No results. Try another keyword.",
	["Chọn Bộ skin để thử cả bộ."]="Choose Bundles to try a full outfit.",
	["Bộ đã lưu và đã mặc được giữ trong phiên này."]="Saved looks and history last for this session.",
	["Đã lưu vào Tủ đồ trong phiên này."]="Saved to Closet for this session.",
	["Đã về nhân vật gốc."]="Original avatar restored.",
	["Sẽ mặc lại khi hồi sinh."]="Restoring your look on respawn.",
	["Chưa thể mặc lại trên nhân vật này."]="Cannot restore the look on this avatar.",
	["Chọn một món hoặc thử Ngẫu nhiên."]="Choose an item or tap Random.",
	["Đang quét  ·  Chạm để tắt"]="Scanning  ·  Tap to stop",
	["Tắt giảm tải"]="Turn off performance mode",
	["Đang áp dụng lựa chọn…"]="Applying settings…",
	["Đang khôi phục…"]="Restoring…",
	["Bật giảm tải"]="Enable performance mode",
	["Giao diện & thông tin"]="Appearance & info",
	["Giao diện & thông tin  ·  v17"]="Appearance & info  ·  v17",
	["Sáng"]="Light",
	["Tối"]="Dark",
	["NGÔN NGỮ"]="LANGUAGE",
	["GIAO DIỆN"]="APPEARANCE",
	["Mới trong Avatar Studio v18"]="New in Avatar Studio v18",
	["Kính sáng và tối, menu song ngữ. Dấu chọn trên thẻ, tìm kiếm và bộ lọc mới."]="Light and dark glass, two languages, selection marks, new search and filters.",
}
function glass.translate(s)
	if not glass.english then return s end
	if glass.en[s] then return glass.en[s] end
	local num,rest=s:match("^(%d+)(.*)$")
	if num then
		if rest==" hiệu ứng và chi tiết đã giảm" then return num.." effects and details reduced" end
		if rest==" món" then return num..(num=="1" and " item" or " items") end
		if rest:find(" người chơi",1,true) then return num.." players · Select one and tap Copy" end
		if rest:find(" món ·",1,true) then return num.." items · Tap one to try it" end
		if rest:find(" gợi ý",1,true) then return num.." Roblox suggestions" end
		if rest:find(" kết quả",1,true) or rest:find(" mục dự phòng",1,true) then
			local t=s:gsub(" kết quả"," results"):gsub(" mục dự phòng"," offline items")
			return (t:gsub("Hết trang Roblox","End of results"):gsub("Cuộn để xem thêm","Scroll for more"))
		end
	end
	if s:find("^Bộ %d+") then return (s:gsub("^Bộ ","Look "):gsub(" đã lưu trong Tủ đồ › Đã lưu%."," saved in Closet › Saved.")) end
	if s:find("^Đang tải ") then return (s:gsub("^Đang tải ","Loading ")) end
	if s:find("^Đã bỏ lưu ") then return (s:gsub("^Đã bỏ lưu ","Unsaved ")) end
	if s:find("^Chưa phát được ") then return "Cannot play animation · Original pose kept" end
	local first,tail=s:match("^(.-) · (.+)$")
	if first then
		if tail=="Không tải được" then return (glass.en[first] or first).." · Could not load" end
		if tail:find(" · Dáng tĩnh$") then tail=tail:gsub(" · Dáng tĩnh$"," · Still") end
		return (glass.en[first] or first).." · "..(glass.en[tail] or tail)
	end
	local top,note=s:match("^(.-)\n(.*)$")
	if top then return top.."\n"..(glass.en[note] or note) end
	return s
end
function glass.say(o,s)
	glass.strings[o]=s
	o.Text=glass.translate(s)
end
function glass.key(c)
	return math.round(c.R*255)*65536+math.round(c.G*255)*256+math.round(c.B*255)
end
do
	local function pair(day,night) glass.palette[glass.key(day)]=night end
	pair(bg,rgb(29,29,34))
	pair(slate,rgb(44,44,53))
	pair(tile,rgb(55,55,65))
	pair(ink,rgb(247,246,251))
	pair(muted,rgb(202,201,213))
	pair(lilac,rgb(201,199,216))
	pair(accent,rgb(243,241,250))
	pair(red,rgb(255,166,178))
	pair(mint,rgb(137,225,188))
	pair(glass.white,rgb(55,54,65))
	pair(rgb(176,174,185),rgb(10,10,16))
	pair(rgb(253,253,255),rgb(81,81,94))
	pair(rgb(222,221,229),rgb(77,75,89))
	pair(rgb(255,239,239),rgb(79,40,50))
	pair(rgb(232,245,237),rgb(31,67,57))
	pair(rgb(255,234,234),rgb(80,39,47))
	pair(rgb(152,69,97),rgb(255,167,194))
end
function glass.shade(o,key,c)
	if not glass.dark then return c end
	if key=="Color" and c==glass.white then
		return (o.Thickness or 1)>1 and rgb(183,183,197) or rgb(153,153,166)
	end
	if key=="BackgroundColor3" and o.Name=="Selection" then return rgb(104,103,119) end
	if key=="BackgroundColor3" and o.Name=="Wardrobe" then return rgb(40,39,49) end
	if key=="BackgroundColor3" and (o.Name=="Hero" or o.Name=="Utilities" or o.Name=="Backdrop") then return rgb(58,57,69) end

	if (key=="TextColor3" and (c==slate or c==glass.white)) or (key=="BackgroundColor3" and o.Name=="Line" and c==glass.white) then return rgb(26,25,33) end
	return glass.palette[glass.key(c)] or c
end
function glass.paint(o,key,c)
	local record=glass.colors[o]
	if not record then record={} glass.colors[o]=record end
	record[key]=c
	o[key]=glass.shade(o,key,c)
end
function glass.setTheme(dark)
	glass.dark=dark
	if glass.inkLogo then glass.inkLogo() end
	for o,props in pairs(glass.colors) do
		for key,c in pairs(props) do o[key]=glass.shade(o,key,c) end
	end
	for g,normal in pairs(glass.gradients) do
		g.Color=dark and normal.night or normal.day
	end
end

local function ui(kind,owner,props,radius)
	local obj=Instance.new(kind)
	for k,v in pairs(props) do
		if k=="Text" and kind~="TextBox" and v~="" then
			glass.say(obj,v)
		elseif k=="TextColor3" or k=="PlaceholderColor3" or k=="ScrollBarImageColor3"
			or (k=="BackgroundColor3" and props.BackgroundTransparency~=1) or (k=="Color" and kind=="UIStroke") then
			glass.paint(obj,k,v)
		else obj[k]=v end
	end
	if radius then Instance.new("UICorner",obj).CornerRadius=UDim.new(0,radius) end
	obj.Parent=owner
	return obj
end
local function place(o,x,y,w,h)
	o.Position=UDim2.fromOffset(x,y)
	o.Size=UDim2.fromOffset(w,h)
	return o
end
local function rect(owner,id,x,y,w,h,color,r)
	return place(ui("Frame",owner,{Name=id,BackgroundColor3=color or bg,
		BorderSizePixel=0,BackgroundTransparency=color and 0 or 1},r),x,y,w,h)
end
local function gradient(o,a,b)
	return ui("UIGradient",o,{Rotation=55,Color=ColorSequence.new(a,b)})
end
local function stroke(o,color)
	return ui("UIStroke",o,{Color=color,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
function glass.surface(o,alpha,strong)
	o.BackgroundTransparency=alpha
	local edge=stroke(o,glass.white)
	edge.Thickness=strong and 1.18 or .78
	edge.Transparency=strong and .12 or .68
	if not strong and not o.Name:match("^Suggestion") then
		local glint=gradient(edge,glass.white,rgb(199,199,211))
		glint.Rotation=67
		glint.Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.47,.85),
			NumberSequenceKeypoint.new(1,.23)})
		table.insert(glass.effects,glint)
	end
	if strong then
		-- Opposing highlights break up the contour without adding a screen blur.
		local sheen=gradient(edge,glass.white,glass.white)
		sheen.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,glass.white),
			ColorSequenceKeypoint.new(.17,glass.white),
			ColorSequenceKeypoint.new(.44,rgb(164,161,178)),
			ColorSequenceKeypoint.new(.78,glass.white),
			ColorSequenceKeypoint.new(1,rgb(175,174,184))
		})
		sheen.Rotation=56
		sheen.Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,.01),
			NumberSequenceKeypoint.new(.15,.27),
			NumberSequenceKeypoint.new(.41,.84),
			NumberSequenceKeypoint.new(.68,.55),
			NumberSequenceKeypoint.new(.92,.12),
			NumberSequenceKeypoint.new(1,.42)
		})
		table.insert(glass.effects,sheen)
		-- Narrow inner bevel like the two opposing edge bands in V4.
		local radius=({Wardrobe=30,Hero=26,Selection=18,Studio3D=30,Backdrop=24})[o.Name]
		if radius then
			local inset=radius==18 and 2 or 3
			local rim=ui("Frame",o,{Name="InnerRim",Active=false,BackgroundTransparency=1,
				BorderSizePixel=0,Position=UDim2.fromOffset(inset,inset),
				Size=UDim2.new(1,-2*inset,1,-2*inset)},radius-inset)
			local inner=stroke(rim,rgb(83,81,99))
			inner.Transparency=.82
			inner.Thickness=1
			local falloff=gradient(inner,glass.white,glass.white)
			falloff.Rotation=72
			falloff.Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,.94),NumberSequenceKeypoint.new(.46,.98),
				NumberSequenceKeypoint.new(.9,.32),NumberSequenceKeypoint.new(1,.12)})
			table.insert(glass.effects,inner)
			if o.Name=="Wardrobe" then glass.rimLight=sheen end
		end
	end
	table.insert(glass.effects,edge)
	return o
end
function glass.finish(g)
	table.insert(glass.effects,g)
	return g
end
function glass.panel(o,alpha)
	-- The base colour is also the fallback when the device disables the material.
	glass.paint(o,"BackgroundColor3",slate)
	local inset=o.Name=="Hero" or o.Name=="Utilities" or o.Name=="Backdrop"
	local g=glass.finish(gradient(o,slate,bg))
	if o.Name=="Wardrobe" then glass.lens=g end
	g.Rotation=inset and 54 or 61
	g.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,glass.white),
		ColorSequenceKeypoint.new(.23,inset and rgb(253,253,255) or rgb(241,241,247)),
		ColorSequenceKeypoint.new(.58,inset and rgb(232,232,241) or rgb(214,213,224)),
		ColorSequenceKeypoint.new(.82,inset and rgb(247,247,252) or rgb(233,232,240)),
		ColorSequenceKeypoint.new(1,glass.white)
	})
	glass.gradients[g]={day=g.Color,night=ColorSequence.new({
		ColorSequenceKeypoint.new(0,glass.white),
		ColorSequenceKeypoint.new(.3,rgb(206,206,222)),
		ColorSequenceKeypoint.new(.62,rgb(162,160,179)),
		ColorSequenceKeypoint.new(1,rgb(221,221,234))
	})}
	if o.Name=="Wardrobe" or inset then
		g.Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.38,.012),
			NumberSequenceKeypoint.new(.72,.035),NumberSequenceKeypoint.new(1,.01)
		})
	end
	return glass.surface(o,math.min(alpha,inset and .10 or .115),true)
end
function glass.brand(o)
	glass.paint(o,"BackgroundColor3",accent)
	glass.surface(o,.02,true)
	local shine=glass.finish(gradient(o,glass.white,rgb(124,121,148)))
	shine.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,glass.white),
		ColorSequenceKeypoint.new(.32,rgb(203,201,220)),
		ColorSequenceKeypoint.new(.68,rgb(130,127,150)),
		ColorSequenceKeypoint.new(1,glass.white)
	})
	shine.Rotation=62
	glass.gradients[shine]={day=shine.Color,night=ColorSequence.new(glass.white,rgb(203,202,222))}
end
-- Twenty-unit icons built from rounded strokes. No emoji fonts or remote image assets.
function glass.icon(parent,name,x,y,tint)
	local color=tint or ink
	local holder=rect(parent,"Glyph",0,0,20,20)
	holder.Position=UDim2.new(.5,x-10,.5,y-10)
	local function line(x1,y1,x2,y2)
		local dx,dy=x2-x1,y2-y1
		local bar=rect(holder,"Line",0,0,math.sqrt(dx*dx+dy*dy)+1,1.65,color,2)
		bar.AnchorPoint=Vector2.new(.5,.5)
		bar.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
		bar.Rotation=math.deg(math.atan2(dy,dx))
	end
	local function ring(x0,y0,w,h,r)
		local cell=rect(holder,"Ring",x0,y0,w,h,nil,r)
		stroke(cell,color).Thickness=1.65
	end
	local function path(coords)
		for i=1,#coords-3,2 do line(coords[i],coords[i+1],coords[i+2],coords[i+3]) end
	end
	if name=="pulse" then
		path({1,11,5,11,8,3,12,17,15,9,19,9})
	elseif name=="tiles" then
		for _,u in ipairs({2,11.5}) do
			for _,v in ipairs({2,11.5}) do ring(u,v,6.5,6.5,2) end
		end
	elseif name=="people" then
		ring(4.5,2,6,6,3)
		ring(13,4,4,4,2)
		local function shoulders(cx,cy,r)
			for i=0,7 do
				local a,b=math.pi*i/8,math.pi*(i+1)/8
				line(cx+r*math.cos(a),cy-r*math.sin(a),cx+r*math.cos(b),cy-r*math.sin(b))
			end
		end
		shoulders(7.5,16.75,6)
		path({14.7,11.5,16.5,12.25,18,14,18.5,16.75})
	elseif name=="hanger" then
		-- A symmetrical T-shirt silhouette, with a centered neckline.
		path({5.5,3,7,2.5,8,4,10,4.75,12,4,13,2.5,14.5,3})
		path({5.5,3,1,6,3,10,5.5,9,5.5,17.5,14.5,17.5,14.5,9,17,10,19,6,14.5,3})
	elseif name=="filter" then
		line(2,6,5,6) ring(5,3.5,5,5,3) line(10,6,18,6)
		line(2,14,10,14) ring(10,11.5,5,5,3) line(15,14,18,14)
	elseif name=="check" then
		path({5,10,8.5,13.5,15,6.5})
	elseif name=="reset" then
		line(3,10,17,10)
		path({9,4,3,10,9,16})
	elseif name=="bookmark" then
		path({4,17.5,4,3,5,2,15,2,16,3,16,17.5,10,13.5,4,17.5})
	elseif name=="back" then
		path({12,4,6,10,12,16})
	elseif name=="next" then
		path({8,4,14,10,8,16})
	elseif name=="close" then
		line(5,5,15,15) line(15,5,5,15)
	elseif name=="fold" then
		path({4,7,10,13,16,7})
	elseif name=="search" then
		ring(2,2,12,12,6)
		line(12.5,12.5,17.5,17.5)
	end
	return holder
end
function glass.tint(holder,color)
	for _,part in ipairs(holder:GetChildren()) do
		local border=part:FindFirstChildOfClass("UIStroke")
		if border then glass.paint(border,"Color",color) else glass.paint(part,"BackgroundColor3",color) end
	end
end
function glass.depth(visible)
	for _,shadow in ipairs(glass.shadows) do shadow.Visible=visible and not glass.light end
end
function glass.apply(light)
	glass.low,glass.high=0,0
	glass.ultra=glass.mode==4

	if light~=glass.light then
		glass.light=light
		glass.depth(glass.root.Visible)
		for _,v in ipairs(glass.effects) do v.Enabled=not light end
	end
	if glass.shimmer then glass.shimmer() end
	if glass.control then
		glass.say(glass.control,"Giao diện  ·  "..({"Tự động","Nhẹ","Cân bằng","Ultra"})[glass.mode])
		glass.say(glass.note,light and "Giảm viền sáng, giữ chuyển động và chất liệu." or "Hiệu ứng kính tĩnh, giữ nguyên chất liệu avatar.")
	end
end
function glass.sample(fps)
	if glass.mode~=1 then return end
	glass.low=fps<29 and glass.low+1 or 0
	glass.high=fps>43 and glass.high+1 or 0
	if glass.low>=3 and not glass.light then glass.apply(true)
	elseif glass.high>=6 and glass.light then glass.apply(false) end
end
local function text(owner,id,x,y,w,h,str,size,color,button)
	local o=ui(button and "TextButton" or "TextLabel",owner,{
		Name=id,BackgroundColor3=button or tile,BackgroundTransparency=button and 0 or 1,
		BorderSizePixel=0,Text=str,TextColor3=color or ink,Font=Enum.Font.GothamBold,
		TextSize=size,TextTruncate=Enum.TextTruncate.AtEnd,
		TextXAlignment=button and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	},button and 14 or nil)
	return place(o,x,y,w,h)
end
local function btn(owner,id,x,y,w,h,str,color)
	local primary=color==accent
	local b=text(owner,id,x,y,w,h,str,14,primary and slate or ink,color or tile)
	b.AutoButtonColor=false
	local corner=b:FindFirstChildOfClass("UICorner")
	corner.CornerRadius=UDim.new(0,id:match("^Item") and 19 or 30)
	if id:match("^Category") or id:match("^Group") then
		b.BackgroundTransparency=.22
	elseif id:match("^Item") then
		b.BackgroundTransparency=.24
	elseif primary then
		glass.surface(b,.018,false)
		glass.finish(gradient(b,glass.white,rgb(227,227,235))).Rotation=89
	elseif id=="Browse" or id=="Server" or id=="Picks" then
		b.BackgroundTransparency=1
	else
		glass.surface(b,.25,false)
		b.Font=Enum.Font.GothamMedium
	end
	if owner:IsA("ScrollingFrame") then glass.watch(b,owner) end
	return b
end
local function pic(owner,id,x,y,w,h)
	return place(ui("ImageLabel",owner,{Name=id,BackgroundTransparency=1,Image="",
		ScaleType=Enum.ScaleType.Fit}),x,y,w,h)
end
local function highlight(b,on)
	glass.paint(b,"BackgroundColor3",on and accent or tile)
	glass.paint(b,"TextColor3",on and slate or ink)
	b.BackgroundTransparency=on and .01 or .21
	b.Font=on and Enum.Font.GothamBold or Enum.Font.GothamMedium
end
local gui=ui("ScreenGui",parent,{Name="MobileFPSPanel",ResetOnSpawn=false,DisplayOrder=25,
	ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
-- Keep the shadow behind the panel and away from the input hit targets.
glass.shadows={}
for i=1,3 do
	local shadow=rect(gui,"FloatShadow"..i,0,0,1,1,rgb(28,24,38),32)
	shadow.AnchorPoint=Vector2.new(.5,.5)
	shadow.Active=false
	shadow.BackgroundTransparency=({.90,.935,.966})[i]
	glass.shadows[i]=shadow
end
local panel=rect(gui,"Wardrobe",0,0,628,364,bg,30)
glass.root=panel
panel.Active=true
panel.ZIndex=2
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
glass.panel(panel,.22)
local scale=ui("UIScale",panel,{Scale=1})
local inputService=game:GetService("UserInputService")
local opener=ui("TextButton",gui,{Name="Open",Text="",TextSize=15,Font=Enum.Font.GothamBold,
	TextColor3=ink,BackgroundColor3=ink,BorderSizePixel=0,AutoButtonColor=false,
	Size=UDim2.fromOffset(52,52),Active=true,Visible=false},26)
glass.brand(opener)
-- BX silhouette stored as horizontal runs. Use one shared texture if editable
-- images are permitted. The small fallback is local and needs no asset ID.
do
	local spans="ffffffffffffffffffffff6d6effff6c6dffff6b6cff6a6bff6a6bff696aff696aff6869ff6768ff6768ff6667ff6667ff65668892ff64667c91ff16464b6064657a90ff194a4d606365798fff1c4c4f5f6264788eff1f4e515e6264778cff224f525e6164768bff2451535d6165768aff2651545d60657589ff2852555c5f667488ff2853555b5f6673878e95ff28364253565b5e6772868f9aff27364453565a5e677185939cff27364553565a5d687184959dff2635465356595c687083969eff2635465356585c696f82969eff2534465356585b696e81959eff2534465356585b6a6d80959eff2533465356585a6a6d7f949dff243346525657596b6c7e949dff243346525557597d939cff233245515457587c929bff233244515456587b919aff223143505356587a8f99ff2231424f525558798e98ff2230414e5155565758788d97ff21303f4d5054565758778b96ff21303d4b4e53555758768a95ff204a4d51545759758894ff20484b5053575a748792ff1f46494e52575a738591ff1f43474b4f585c728390ff1f3f44474b595e71828eff1e3b43454872808dff1e42464d525960727e8bff1d46495053585c737c89ff1d494b5254575a747a88ff1c4b4c53545659747886ff1c2c3a4c4e56575d5e757684ff1b2b3d4d4f55575c5d82ff1b2b3e4e5055565b5c80ff1b2a3f4e505a5b7eff15171a2a404f51595b7cff13151a29404f51585a7aff12131929404f5157597aff10121928404f5156587aff0e111828404f5155587bff0d0f18283f4f51545761627cff0b0e18273f4e5153565e607cff0a0d17273e4e5052555b5d7dff080c17263d4d505155585b7eff070b16263c4d4f5054555867697fff060a16253b4c56656a7fff050915253a4b53626b80ff04091524384a50606b81ff0408142435474d5f6c82ff0308142431434a5e6c82ff0308143f465d6d83ff0208133b425c6e84ff020813363d5b6e85ff02091231395a6f86ff030a122a33484b5a7087ff040c12212e444a597088ff050f263f49587189ff063b4857728aff09364756728bff0d314655738dff142745547e8eff444a8b90ff4348ff4246ff4245ff4143ff4042ff3f40ff3e3fff3d3eff3c3dff3b3cffffffffffffffffff"
	local small="ffffffffffff1f24ff07191e23ff0a1718191d22ff0a0e111a1c212527ff090d1116171a1b202527ff090d111f2427ff080c101e2326ff081d2225ff071d2023ff071d1e22ff070b0f20ff060a101fff0203060a0f1fff010305090e1315191a20ff010205181b21ff010304171c22ff020f12161c23ff11132224ff1011ffffffff"
	local texture
	local function rows(data,draw)
		local x,y=nil,0
		for n in data:gmatch("%x%x") do
			local v=tonumber(n,16)
			if v==255 then y=y+1 x=nil
			elseif x then draw(x,y,v) x=nil
			else x=v end
		end
	end
	local ok,content=pcall(function()
		local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(160,112)})
		texture=img
		local pixels=buffer.create(160*112*4)
		rows(spans,function(x,y,r)
			for col=x,r-1 do buffer.writeu32(pixels,(y*160+col)*4,0xffffffff) end
		end)
		img:WritePixelsBuffer(Vector2.new(0,0),Vector2.new(160,112),pixels)
		return Content.fromObject(img)
	end)
	if texture then gui.Destroying:Connect(function() texture:Destroy() end) end
	local marks={}
	function glass.bx(owner,w,h,large)
		local size=math.floor(w*(large and .90 or .79))
		local tall=math.round(size*.7)
		local holder=rect(owner,"BX",math.floor((w-size)/2),math.floor((h-tall)/2),size,tall)
		if ok and content then
			local icon=pic(holder,"BXInk",0,0,size,tall)
			if pcall(function() icon.ImageContent=content end) then
				marks[#marks+1]={image=icon,large=large}
				return
			end
			icon:Destroy()
		end
		local lines={}
		local res=large and 160 or 40
		rows(large and spans or small,function(x,y,r)
			local line=rect(holder,"BXLine",0,0,1,1)
			line.Position=UDim2.fromScale(x/res,y/(res*.7))
			line.Size=UDim2.fromScale((r-x)/res,1.04/(res*.7))
			line.BackgroundTransparency=0
			lines[#lines+1]=line
		end)
		marks[#marks+1]={lines=lines,large=large}
	end
	function glass.releaseLogo()
		if marks[#marks] and marks[#marks].large then table.remove(marks) end
	end
	function glass.inkLogo()
		for _,m in ipairs(marks) do
			local c=(glass.dark==m.large) and glass.white or ink
			if m.image then m.image.ImageColor3=c
			else for _,line in ipairs(m.lines) do line.BackgroundColor3=c end end
		end
	end
end
glass.bx(opener,52,52,false)
local drag,buttonX,buttonY=nil,14,84
local function dock(x,y)
	local size=gui.AbsoluteSize
	buttonX=math.clamp(x,6,math.max(6,size.X-58))
	buttonY=math.clamp(y,6,math.max(6,size.Y-58))
	opener.Position=UDim2.fromOffset(buttonX,buttonY)
end
-- Render once per frame, independent of the touch sampling rate.
function glass.stopDock()
	if glass.dockStep then glass.dockStep:Disconnect() glass.dockStep=nil end
end
function glass.followDock(x,y)
	local size=gui.AbsoluteSize
	glass.dx=math.clamp(x,6,math.max(6,size.X-58))
	glass.dy=math.clamp(y,6,math.max(6,size.Y-58))
	if glass.dockStep then return end
	glass.dockStep=run.Heartbeat:Connect(function(dt)
		local dx,dy=glass.dx-buttonX,glass.dy-buttonY
		if dx*dx+dy*dy<.25 then
			glass.stopDock()
			dock(glass.dx,glass.dy)
		else
			local a=1-math.exp(-math.min(dt,.05)*22)
			dock(buttonX+dx*a,buttonY+dy*a)
		end
	end)
end
local touch=Enum.UserInputType.Touch
local mouse=Enum.UserInputType.MouseButton1
opener.InputBegan:Connect(function(ev)
	if not opener.Visible or not gui.Enabled then return end
	if drag then
		local state=drag.source.UserInputState
		if not state or (state~=Enum.UserInputState.End and state~=Enum.UserInputState.Cancel) then return end
	end
	if ev.UserInputType~=touch and ev.UserInputType~=mouse then return end
	glass.stopDock()
	glass.draggedBX=nil
	drag={source=ev,mouse=ev.UserInputType==mouse,x=ev.Position.X,y=ev.Position.Y,bx=buttonX,by=buttonY}
end)
-- Prefer native touch inertia. If a control consumes the swipe without moving
-- its parent, drive the same canvas from the original touch, never both.
function glass.watch(control,frame)
	control.InputBegan:Connect(function(ev)
		if drag or not panel.Visible or (ev.UserInputType~=touch and ev.UserInputType~=mouse) then return end
		glass.swipe=nil
		drag={source=ev,x=ev.Position.X,y=ev.Position.Y,mouse=ev.UserInputType==mouse,
			frame=frame,origin=frame and frame.CanvasPosition,header=not frame,
			bx=glass.x or 0,by=glass.y or 0}
	end)
end
function glass.scroll(frame,horizontal)
	frame.ScrollingEnabled=true
	frame.ClipsDescendants=true
	frame.Active=true
	glass.watch(frame,frame)
	if horizontal then glass.horizontal=frame end
end
function glass.tap(button,fn)
	button.Activated:Connect(function(ev)
		if ev and ev==glass.swipe then return end
		fn()
	end)
end
function glass.moveMenu(x,y)
	local screen=gui.AbsoluteSize
	local left=math.max(0,(screen.X-glass.w)*.5-4)
	local top=math.max(0,(screen.Y-glass.h)*.5-4)
	glass.x=math.clamp(x,-left,left)
	glass.y=math.clamp(y,-top,top+glass.h*.45)
	panel.Position=UDim2.new(.5,glass.x,.5,glass.y)
	for i,shadow in ipairs(glass.shadows) do
		shadow.Position=UDim2.new(.5,glass.x,.5,glass.y+scale.Scale*(1+i*1.65))
	end
end
function glass.pan(d,dx,dy)
	local f=d.frame
	local horizontal=f==glass.horizontal
	local axis=horizontal and "X" or "Y"
	local delta=horizontal and dx or dy
	if not d.manual and math.abs(f.CanvasPosition[axis]-d.origin[axis])>1 then d.native=true end
	if d.native then return end
	local extent=math.max(0,f.AbsoluteCanvasSize[axis]-f.AbsoluteWindowSize[axis])
	if extent==0 then return end
	d.manual=true
	local value=math.clamp(d.origin[axis]-delta,0,extent)
	f.CanvasPosition=horizontal and Vector2.new(value,0) or Vector2.new(0,value)
end
glass.handle=rect(panel,"MenuHandle",0,0,130,60)
glass.handle.Active=true
glass.handle.ZIndex=4
glass.watch(glass.handle)
local moved=inputService.InputChanged:Connect(function(ev)
	if not drag then return end
	if ev~=drag.source and not (drag.mouse and ev.UserInputType==Enum.UserInputType.MouseMovement) then return end
	local dx,dy=ev.Position.X-drag.x,ev.Position.Y-drag.y
	local limit=(drag.header or drag.frame or drag.mouse) and 49 or 144
	if drag.dragged or dx*dx+dy*dy>=limit then
		drag.dragged=true
		if drag.frame then
			glass.swipe=drag.source
			glass.pan(drag,dx,dy)
		elseif drag.header then glass.moveMenu(drag.bx+dx,drag.by+dy)
		else
			glass.draggedBX=drag.source
			glass.followDock(drag.bx+dx,drag.by+dy)
		end
	end
end)
local ended=inputService.InputEnded:Connect(function(ev)
	if not drag or (ev~=drag.source and not (drag.mouse and ev.UserInputType==mouse)) then return end
	local dx,dy=ev.Position.X-drag.x,ev.Position.Y-drag.y
	if drag.frame or drag.header then drag=nil return end
	local tap=not drag.dragged and dx*dx+dy*dy<(drag.mouse and 49 or 144) and ev.UserInputState~=Enum.UserInputState.Cancel
	drag=nil
	if tap and gui.Enabled and opener.Visible then glass.openStudio() end
end)
opener.Activated:Connect(function(ev)
	if opener.Visible and gui.Enabled and not glass.draggedBX and (not drag or not drag.dragged)
		and (not ev or ev.UserInputState~=Enum.UserInputState.Cancel) then glass.openStudio() end
end)
local blurred=inputService.WindowFocusReleased:Connect(function() drag=nil glass.stopDock() end)
local logo=rect(panel,"Logo",16,12,40,40,ink,20)
glass.brand(logo)
glass.bx(logo,40,40,false)
glass.inkLogo()
glass.brandName=text(panel,"Brand",66,10,192,24,"Avatar Studio",19)
glass.source=text(panel,"Subtitle",67,33,102,16,"by beck",12,muted)
glass.source.Font=Enum.Font.GothamMedium
local badge=text(panel,"FPS",0,0,72,34,"— FPS",13,mint)
badge.TextXAlignment=Enum.TextXAlignment.Center
glass.paint(badge,"BackgroundColor3",rgb(232,245,237))
badge.BackgroundTransparency=.15
ui("UICorner",badge,{CornerRadius=UDim.new(0,18)})
local hide=btn(panel,"Hide",0,0,40,38,"")
glass.icon(hide,"fold",0,0)
hide.TextSize=23
local graphics=btn(panel,"Graphics",0,0,96,38,"Giảm lag",slate)
graphics.TextSize=12
local settings=btn(panel,"Settings",0,0,72,38,"",slate)
glass.settingsIcon=glass.icon(settings,"filter",0,0)
glass.gfxIcon=glass.icon(graphics,"pulse",0,0)
-- Marketplace taxonomy and per-slot replacement rules.
glass.quickTheme=btn(panel,"QuickTheme",0,0,40,40,"",slate)
glass.quickLang=btn(panel,"QuickLanguage",0,0,42,40,"VI",slate)
glass.quickLang.TextSize=12
do
	local disc=rect(glass.quickTheme,"Contrast",11,11,18,18,glass.white,9)
	stroke(disc,ink).Thickness=1.45
	local g=gradient(disc,ink,glass.white)
	g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,ink),ColorSequenceKeypoint.new(.49,ink),
		ColorSequenceKeypoint.new(.51,glass.white),ColorSequenceKeypoint.new(1,glass.white)})
	g.Rotation=0
end
local shop={includeOff=true,group=1,buttons={},saved={},nextSave=0}
shop.groups={
	{"Tất cả"}, {"Bộ skin",nil,"BodyParts DynamicHeadAvatar"},
	{"Áo","Shirt TShirt ShirtAccessory TShirtAccessory SweaterAccessory"},
	{"Quần","Pants PantsAccessory ShortsAccessory"},
	{"Khoác","JacketAccessory SweaterAccessory"},
	{"Váy","DressSkirtAccessory"}, {"Giày",nil,"Shoes"},
	{"Tóc","HairAccessory"}, {"Mũ","Hat"},
	{"Mặt","Face FaceAccessory EyebrowAccessory EyelashAccessory"},
	{"Cổ","NeckAccessory"}, {"Vai","ShoulderAccessory"}, {"Lưng","BackAccessory"},
	{"Trước","FrontAccessory"}, {"Eo","WaistAccessory"},
	{"Classic","Shirt Pants TShirt"}, {"Đầu","Head DynamicHead","DynamicHead"},
	{"Animation",nil,"Animations"}, {"Emote","EmoteAnimation"},
	{"Đầu động",nil,"DynamicHead"}, {"Makeup","FaceMakeup LipMakeup EyeMakeup"},
	{"Áo 3D","ShirtAccessory TShirtAccessory"}, {"Quần 3D","PantsAccessory ShortsAccessory"},
	{"Áo in","TShirt"}, {"Áo 2D","Shirt"}, {"Quần 2D","Pants"},
	{"Mày, mi","EyebrowAccessory EyelashAccessory"}, {"Mặt 2D","Face"},
	{"Động tác","IdleAnimation WalkAnimation RunAnimation JumpAnimation FallAnimation SwimAnimation ClimbAnimation"},
	{"Cơ thể","Torso LeftArm RightArm LeftLeg RightLeg"}, {"Thân","Torso"},
	{"Miễn phí"}, {"Mắt","EyeMakeup"}, {"Môi","LipMakeup"}, {"Nền mặt","FaceMakeup"},
	{"Trang phục","Shirt Pants TShirt ShirtAccessory TShirtAccessory SweaterAccessory DressSkirtAccessory JacketAccessory PantsAccessory ShortsAccessory","Shoes"},
	{"Phụ kiện","Hat HairAccessory FaceAccessory NeckAccessory ShoulderAccessory FrontAccessory BackAccessory WaistAccessory"},
	{"Áo len","SweaterAccessory"},{"Áo khoác","JacketAccessory"},{"Quần đùi","ShortsAccessory"},
	{"Áo thun 3D","TShirtAccessory"},{"Lông mày","EyebrowAccessory"},{"Lông mi","EyelashAccessory"},
	{"Phụ kiện mặt","FaceAccessory"},{"Giày lẻ","LeftShoeAccessory RightShoeAccessory"},
	{"Tay & chân","LeftArm RightArm LeftLeg RightLeg"},{"Cộng đồng"},{"Phối sẵn"}
}
shop.types={
	Shirt={"shirt","Áo Classic","Shirt"}, Pants={"pants","Quần Classic","Pants"},
	TShirt={"graphic","Áo in","GraphicTShirt"}, Face={"face","Mặt","Face"},
	Head={"head","Đầu","Head"},DynamicHead={"head","Đầu","Head"},
	ShirtAccessory={"top","Áo 3D",nil,"Shirt",4},TShirtAccessory={"top","Áo thun 3D",nil,"TShirt",3},
	PantsAccessory={"bottom","Quần 3D",nil,"Pants",1},ShortsAccessory={"bottom","Quần ngắn",nil,"Shorts",1},
	DressSkirtAccessory={"bottom","Váy",nil,"DressSkirt",2}, JacketAccessory={"jacket","Áo khoác",nil,"Jacket",6},
	SweaterAccessory={"sweater","Áo len",nil,"Sweater",5},
	Hat={"hat","Mũ",nil,"Hat"},HairAccessory={"hair","Tóc",nil,"Hair"},
	FaceAccessory={"glasses","Phụ kiện mặt",nil,"Face"}, NeckAccessory={"neck","Cổ",nil,"Neck"},
	ShoulderAccessory={"shoulder","Vai",nil,"Shoulder"},FrontAccessory={"front","Trước",nil,"Front"},
	BackAccessory={"back","Lưng",nil,"Back"}, WaistAccessory={"waist","Eo",nil,"Waist"},
	EyebrowAccessory={"brow","Lông mày",nil,"Eyebrow"},EyelashAccessory={"lash","Lông mi",nil,"Eyelash"},
	Shoes={"shoes","Giày"}, HeadPack={"head","Đầu động"},
	Animations={"motions","Gói chuyển động"}, EmoteAnimation={"emote","Emote"},
	MoodAnimation={"mood","Biểu cảm","MoodAnimation"},
	LeftShoeAccessory={"leftshoe","Giày trái",nil,"LeftShoe",7},
	RightShoeAccessory={"rightshoe","Giày phải",nil,"RightShoe",7},
	FaceMakeup={"Face","Trang điểm"}, EyeMakeup={"Eye","Trang điểm mắt"}, LipMakeup={"Lip","Son môi"}
}
shop.numeric={[2]="TShirt",[8]="Hat",[11]="Shirt",[12]="Pants",[17]="Head",[18]="Face",
	[41]="HairAccessory",[42]="FaceAccessory",[43]="NeckAccessory",[44]="ShoulderAccessory",
	[45]="FrontAccessory",[46]="BackAccessory",[47]="WaistAccessory",[64]="TShirtAccessory",
	[65]="ShirtAccessory",[66]="PantsAccessory",[67]="JacketAccessory",[68]="SweaterAccessory",
	[69]="ShortsAccessory",[72]="DressSkirtAccessory",[76]="EyebrowAccessory",[77]="EyelashAccessory",[79]="DynamicHead"}
shop.states={{"Idle","Đứng",51},{"Walk","Đi bộ",55},{"Run","Chạy",53},{"Jump","Nhảy",52},
	{"Fall","Rơi",50},{"Swim","Bơi",54},{"Climb","Leo",48}}
for _,v in ipairs(shop.states) do
	local name=v[1].."Animation"
	shop.types[name]={name,v[2],name}
	shop.numeric[v[3]]=name
end
for i,v in ipairs({"Torso","RightArm","LeftArm","LeftLeg","RightLeg"}) do
	shop.types[v]={v,({"Thân","Tay phải","Tay trái","Chân trái","Chân phải"})[i],v}
	shop.numeric[26+i]=v
end
for id,v in pairs({[61]="EmoteAnimation",[70]="LeftShoeAccessory",[71]="RightShoeAccessory",
	[78]="MoodAnimation",[88]="FaceMakeup",[89]="LipMakeup",[90]="EyeMakeup"}) do
	shop.numeric[id]=v
end
function shop.assetType(v)
	if not v then return nil end
	return shop.numeric[tonumber(tostring(v))] or tostring(v):match("([%w]+)$")
end
shop.bundleTypes={"BodyParts","Animations","Shoes","DynamicHead","DynamicHeadAvatar"}
shop.words={
	{"dáng người",2,""},{"thân người",2,""},{"bộ đồ",2,""},{"bộ skin",2,""},{"skin",2,""},{"phụ kiện",37,""},{"trang phục",36,""},
	{"hoodie",5,"hoodie"},{"hair",8,"hair"},{"pants",4,"pants"},{"shirt",3,"shirt"},
	{"giày lẻ",45,""},{"áo sweater",38,"sweater"},{"áo hoodie",5,"hoodie"},
	{"gói chuyển động",18,""},{"chuyển động",18,""},{"gói animation",18,""},{"animation",18,""},
	{"biểu cảm",19,""},{"điệu nhảy",19,"dance"},{"nhảy",19,"dance"},{"emote",19,""},{"emotes",19,""},{"remote",19,""},
	{"đầu động",20,""},{"trang điểm",21,""},{"lông mi",27,"eyelashes"},{"lông mày",27,"eyebrows"},
	{"áo 3d",22,""},{"quần 3d",23,""},{"áo 2d",25,""},{"quần 2d",26,""},{"miễn phí",32,""},
	{"áo khoác",5,"jacket"},{"áo len",5,"sweater"},{"áo thun",3,"tshirt"},{"áo",3,"shirt"},
	{"quần jean",4,"jeans"},{"quần dài",4,"pants"},{"quần đùi",4,"shorts"},{"quần",4,"pants"},
	{"váy",6,"dress"},{"giày",7,"shoes"},{"tóc",8,"hair"},{"nón",9,"hat"},{"mũ",9,"hat"},
	{"kính",10,"glasses"},{"mặt",10,"face"},{"dây chuyền",11,"necklace"},{"cánh",13,"wings"},
	{"ba lô",13,"backpack"},{"balo",13,"backpack"},{"đầu",17,"head"}
}
function shop.parse(word)
	local q=word:lower():gsub("^Á","á"):gsub("^Đ","đ"):gsub("^%s+",""):gsub("%s+$","")
	for _,item in ipairs(shop.words) do
		if q==item[1] or q:sub(1,#item[1]+1)==item[1].." " then
			local rest=q:sub(#item[1]+1)
			q=item[3]..rest
			for _,pair in ipairs({{"đen","black"},{"trắng","white"},{"hồng","pink"},{"đỏ","red"},
				{"xanh","blue"},{"tím","purple"},{"vàng","yellow"},{"rộng","baggy"}}) do
				q=q:gsub(" "..pair[1]," "..pair[2])
			end
			return item[2],(q:gsub("^%s+",""))
		end
	end
	return nil,word
end
function shop.label(e)
	if e.userId then return "@"..e.username end
	if e.mix then return "Studio Mix" end
	if e.community then return "Cộng đồng" end
	if e.saved then return "Bộ đồ" end
	if e.offSale then return "Ngừng bán" end
	if e.component then return "Trong gói" end
	if e.account then return "Avatar công khai" end
	if e.directOutfit then return "Bộ Roblox" end
	if e.price==nil then return "Chưa có giá" end
	return e.price==0 and "Miễn phí" or ("R$ "..tostring(e.price))
end
function shop.active(e,p)
	if e.baseSlot then return true end
	if not p then return false end
	if e.kind=="EmoteAnimation" then
		return e.assetId==(p.emote) and not (p.errors and p.errors.Emote)
	end
	if p.entry.id==e.id or p.savedKey==e.id then return true end
	for _,item in ipairs(p.items) do if item.id==e.id then return true end end
	return false
end

local wardrobe=rect(panel,"SkinStudio",0,0,730,420)
local hero=rect(wardrobe,"Hero",14,60,200,306,ink,26)
glass.panel(hero,.10)
local heroImg=pic(hero,"HeroArt",4,20,192,160)
shop.second=pic(hero,"BottomArt",0,0,60,60)
shop.second.Visible=false
shop.inspect=btn(hero,"Inspect3D",10,8,55,36,"3D",slate)
shop.inspect.TextSize=13
shop.splitButton=btn(hero,"SplitBundle",100,121,76,36,"Tách bộ",slate)
shop.splitButton.TextSize=12
shop.splitButton.Visible=false
shop.inspect.Visible=false
local favorite=btn(hero,"Favorite",152,9,39,36,"",slate)
shop.bookmark=glass.icon(favorite,"bookmark",0,0)
local title=text(hero,"Title",12,164,176,25,"",16)
title.TextWrapped=true
local price=text(hero,"Cost",12,190,176,19,"",12,lilac)
local wearButton=btn(hero,"Wear",10,213,180,42,"Mặc ngay",accent)
local shuffle=btn(hero,"Shuffle",10,260,180,36,"Ngẫu nhiên",slate)
shuffle.TextSize=12
wearButton.TextSize=13
local caption=text(hero,"Caption",12,10,125,18,"ĐANG CHỌN",11,lilac)
shop.blank=rect(wardrobe,"EmptyPreview",0,0,220,356,slate,26)
glass.panel(shop.blank,.09)
shop.blank.Visible=false
shop.blankIcon=rect(shop.blank,"EmptySeal",0,0,40,40,glass.white,20)
glass.icon(shop.blankIcon,"search",0,0)
shop.blankTitle=text(shop.blank,"EmptyTitle",0,0,192,28,"",16)
shop.blankTitle.TextXAlignment=Enum.TextXAlignment.Center
shop.blankAction=btn(shop.blank,"EmptyAction",0,0,166,40,"",accent)
local right=rect(wardrobe,"Right",226,60,490,306)
local browse=btn(right,"Browse",0,0,100,38,"Catalog")
local server=btn(right,"Server",0,0,100,38,"Máy chủ")
local picks=btn(right,"Picks",0,0,100,38,"Tủ đồ")
local nav={browse,server,picks}
shop.track=rect(right,"TabRail",0,0,490,42,rgb(176,174,185),22)
shop.track.BackgroundTransparency=.50
glass.finish(gradient(shop.track,rgb(226,226,238),glass.white)).Rotation=86
shop.track.ZIndex=1
shop.slider=rect(shop.track,"Selection",4,4,162,34,glass.white,18)
glass.surface(shop.slider,.085,true)
do
	local g=glass.finish(gradient(shop.slider,glass.white,rgb(236,235,243)))
	g.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.52,.15),
		NumberSequenceKeypoint.new(1,.02)})
	g.Rotation=83
	g.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,glass.white),ColorSequenceKeypoint.new(.31,rgb(249,249,255)),
		ColorSequenceKeypoint.new(.72,rgb(232,232,241)),ColorSequenceKeypoint.new(1,glass.white)})
	glass.gradients[g]={day=g.Color,night=ColorSequence.new(glass.white,rgb(171,171,197))}
	glass.glint=g
end
function shop.selectTab(index,width)
	local cell=(width-8)/3
	local goal=UDim2.fromOffset(4+(index-1)*cell,4)
	if shop.slide then shop.slide:Cancel() shop.slide=nil end
	shop.slider.Size=UDim2.fromOffset(cell,34)
	if not glass.light and TweenInfo and shop.lastTab and shop.lastTab~=index and shop.railWidth==width then
		local curve=TweenInfo.new(.29,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
		shop.slide=game:GetService("TweenService"):Create(shop.slider,curve,{Position=goal})
		shop.slide:Play()
	else shop.slider.Position=goal end
	shop.railWidth,shop.lastTab=width,index
end
-- Reserve real space for symbols. Whitespace widths vary by font and device.
shop.navLabel={}
shop.navIcon={}
for i,b in ipairs(nav) do
	b.ZIndex=2
	local width=({56,61,50})[i]
	local label=text(b,"TabName",0,0,width,34,b.Text,13)
	label.Position=UDim2.new(.5,13-width/2,0,0)
	label.TextXAlignment=Enum.TextXAlignment.Center
	shop.navLabel[i]=label
	shop.navIcon[i]=glass.icon(b,({"tiles","people","hanger"})[i],-width/2-3,0)
	glass.say(b,"")
end
local closet=rect(right,"Closet",0,46,490,262)
-- Catalog/server search and closet shelves occupy the same rectangle.
-- Switch their parents atomically, including decorations and touch targets.
shop.browsing=rect(closet,"SearchPage",0,0,1,1)
shop.library=rect(closet,"ClosetPage",0,0,1,1)
for _,page in ipairs({shop.browsing,shop.library}) do
	page.Size=UDim2.fromScale(1,1)
	page.ClipsDescendants=true
end
shop.library.Visible=false
local input=ui("TextBox",shop.browsing,{Name="Keyword",Text="",PlaceholderText="Tên, ID, @user",
	Font=Enum.Font.Gotham,TextSize=14,TextColor3=ink,PlaceholderColor3=muted,
	BackgroundColor3=slate,ClearTextOnFocus=false,BorderSizePixel=0},22)
input.TextXAlignment=Enum.TextXAlignment.Left
shop.padding=ui("UIPadding",input,{PaddingLeft=UDim.new(0,15),PaddingRight=UDim.new(0,12)})
shop.erase=text(shop.browsing,"ClearKeyword",0,0,38,38,"",12,ink,tile)
shop.erase.BackgroundTransparency=1
shop.erase.ZIndex=3
shop.eraseDisc=rect(shop.erase,"ClearDisc",8,8,22,22,rgb(222,221,229),11)
glass.icon(shop.eraseDisc,"close",0,0)
function shop.syncField()
	local filled=input.Visible and input.Text~=""
	shop.erase.Visible=filled
	if shop.suggest then shop.suggest() end
	if shop.updateEmpty and shop.blank.Visible then shop.updateEmpty() end
	shop.padding.PaddingRight=UDim.new(0,filled and 40 or 12)
end
input:GetPropertyChangedSignal("Text"):Connect(shop.syncField)
local search=btn(shop.browsing,"Search",0,0,44,38,"",slate)
glass.icon(search,"search",0,0)
local sortButton=btn(shop.browsing,"Sort",0,0,112,36,"",tile)
shop.sortTitle=text(sortButton,"SortName",35,0,77,38,"Bộ lọc",13)
shop.sortTitle.TextXAlignment=Enum.TextXAlignment.Center
glass.icon(sortButton,"filter",-40,0)
local filters={}
local sortLabels={"Đề xuất","Bán chạy","Mới","Giá thấp","Yêu thích nhất","Giá cao"}
-- A secondary glass selection follows the active shelf or category.
function shop.liquid(parent,id)
	local pad=rect(parent,id,0,0,1,1,rgb(253,253,255),24)
	glass.surface(pad,.11,true)
	glass.finish(gradient(pad,glass.white,rgb(232,232,243))).Rotation=78
	pad.ZIndex=1
	pad.Visible=false
	return {frame=pad}
end
function shop.seek(state,b,animate)
	local v=state.frame
	if state.move then state.move:Cancel() state.move=nil end
	if not b then v.Visible=false state.button=nil return end
	local goal={Size=b.Size,Position=b.Position}
	if animate and not glass.light and v.Visible and state.button~=b and TweenInfo then
		state.move=game:GetService("TweenService"):Create(v,TweenInfo.new(.24,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),goal)
		state.move:Play()
	else v.Position=b.Position v.Size=b.Size end
	state.button=b
	v.Visible=true
end
function shop.segment(button,on)
	button.ZIndex=2
	button.BackgroundTransparency=on and 1 or .56
	glass.paint(button,"TextColor3",on and ink or muted)
	button.Font=on and Enum.Font.GothamBold or Enum.Font.GothamMedium
end
shop.shelfGlass=shop.liquid(shop.library,"ShelfGlass")
local savedLabels={"Đề xuất","Đã lưu","Đã thử","Đang mặc"}
local shelves={}
for i,kind in ipairs(savedLabels) do
	shelves[i]=btn(shop.library,"Shelf"..i,0,0,100,35,kind,slate)
	shelves[i].TextSize=13
end
local strip=ui("ScrollingFrame",shop.browsing,{Name="Categories",BackgroundTransparency=1,BorderSizePixel=0,
	ScrollBarThickness=2,ScrollBarImageColor3=lilac,ScrollingDirection=Enum.ScrollingDirection.X,
	CanvasSize=UDim2.fromOffset(0,0),CanvasPosition=Vector2.new(0,0),Active=true,ClipsDescendants=true})
do
	local x=0
	glass.scroll(strip,true)
	shop.categoryGlass=shop.liquid(strip,"CategoryGlass")
	shop.quick={}
	-- Four complete chips on narrow screens, six in landscape.
	local widths={[1]=61,[2]=78,[47]=108,[48]=89,[8]=52,[18]=80}
	shop.chipBounds={}
	for _,i in ipairs({1,47,48,2,8,18,36,37,19,20,21,32,3,4,5,6,7,9,10,16}) do
		local g=shop.groups[i]
		local width=widths[i] or math.max(60,math.min(132,28+(utf8.len(g[1]) or 6)*8))
		local b=btn(strip,"Group"..i,x,0,width,34,g[1],slate)
		b.TextSize=13
		shop.quick[i]=b
		shop.chipBounds[i]={left=x,right=x+width}
		x=x+width+6
	end
	strip.CanvasSize=UDim2.fromOffset(x-6,0)
	function shop.revealGroup()
		local bounds=shop.chipBounds[shop.group]
		if not bounds or not shop.width then return end
		local start=strip.CanvasPosition.X/scale.Scale
		if bounds.left<start or bounds.right>start+shop.width then
			strip.CanvasPosition=Vector2.new(math.clamp(bounds.left,0,x-6-shop.width)*scale.Scale,0)
		end
	end
end
local grid
do
	local function resultsFrame(page,id)
		local list=ui("ScrollingFrame",page,{Name=id,BorderSizePixel=0,BackgroundTransparency=1,
	ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=4,ScrollBarImageColor3=lilac,
	CanvasSize=UDim2.fromOffset(0,0),CanvasPosition=Vector2.new(0,0),Active=true,ClipsDescendants=true})
		glass.scroll(list)
		return list
	end
	shop.searchGrid=resultsFrame(shop.browsing,"Results")
	shop.savedGrid=resultsFrame(shop.library,"ClosetResults")
	grid=shop.searchGrid
end
local more=btn(grid,"More",2,0,300,38,"Xem thêm",slate)
local empty=text(shop.blank,"Empty",4,46,290,120,"",13,muted)
empty.TextWrapped=true
empty.TextXAlignment=Enum.TextXAlignment.Center
local cards={}
-- Only one selection badge for the whole recycled grid.
shop.tick=rect(grid,"SelectedItem",0,0,20,20,accent,10)
shop.tick.ZIndex=3
shop.tick.Visible=false
glass.icon(shop.tick,"check",0,0,glass.white)
local columns,cardW,rowH,gridH=4,112,112,220
local draw
-- Reuse only the visible rows and one row of padding on either side.
for i=1,24 do
	local b=btn(grid,"Item"..i,0,0,112,104,"",ink)
	b.ClipsDescendants=true
	glass.paint(b,"BackgroundColor3",glass.white)
	local tint=glass.finish(gradient(b,glass.white,rgb(232,232,241)))
	tint.Rotation=67
	glass.gradients[tint]={day=tint.Color,night=ColorSequence.new(glass.white,rgb(182,182,197))}
	local art=pic(b,"Preview",0,0,78,70)
	local label=text(b,"NameLabel",6,66,100,20,"",12)
	local cost=text(b,"Price",6,85,100,16,"",11,mint)
	local star=rect(b,"Mark",10,10,8,8,rgb(152,69,97),4)
	star.ZIndex=2
	label.Font=Enum.Font.GothamMedium
	cost.Font=Enum.Font.Gotham
	local edge=stroke(b,accent)
	edge.Thickness=1.28
	b.Visible=false
	local second=pic(b,"PairArt",0,0,46,46)
	second.Visible=false
	local skeleton
	if i<=8 then
	skeleton=rect(grid,"Skeleton"..i,0,0,100,100,slate,18)
	skeleton.BackgroundTransparency=.41
	skeleton.Visible=false
	local bar=rect(skeleton,"Placeholder",0,0,1,1,muted,7)
	bar.Position=UDim2.fromScale(.15,.7)
	bar.Size=UDim2.fromScale(.7,.09)
	bar.BackgroundTransparency=.85
	end
	cards[i]={second=second,skeleton=skeleton,button=b,pic=art,title=label,cost=cost,star=star,edge=edge}
end
local menu=rect(panel,"Sorting",0,0,730,454,bg,30)
menu.Visible=false
menu.ZIndex=7
menu.Active=true
glass.panel(menu,0)
do
	local heading=text(menu,"SheetTitle",20,13,204,38,"Bộ lọc và danh mục",17)
	local done=btn(menu,"Done",0,0,40,40,"")
	glass.icon(done,"close",0,0)
	done.Activated:Connect(function() menu.Visible=false end)
	local scroll=ui("ScrollingFrame",menu,{Name="Directory",Active=true,BackgroundTransparency=1,
		BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=lilac,
		ScrollingDirection=Enum.ScrollingDirection.Y,CanvasPosition=Vector2.new(0,0)})
	glass.scroll(scroll)
	local sections={
		{"SẮP XẾP",{}},{"NGUỒN KẾT QUẢ",{}},
		{"KHÁM PHÁ",{1,47,48,2,32,36,37}},{"ÁO QUẦN",{3,4,5,6,7,16,22,23,24,25,26,38,39,40,41}},
		{"ĐẦU & KHUÔN MẶT",{8,10,17,20,21,27,28,33,34,35,42,43,44}},
		{"PHỤ KIỆN",{9,11,12,13,14,15,45}},{"CHUYỂN ĐỘNG & CƠ THỂ",{18,19,29,30,46,31}}
	}
	for i,label in ipairs(sortLabels) do
		filters[i]=btn(scroll,"Filter"..i,0,0,100,38,label,slate)
	end
	shop.off=btn(scroll,"OffSale",0,0,100,38,"Đồ ngừng bán")
	shop.localOnly=btn(scroll,"LocalIndex",0,0,100,38,"Có sẵn")
	shop.related=btn(scroll,"Similar",0,0,100,38,"Tương tự")
	shop.reset=btn(menu,"ClearFilters",0,0,100,38,"Đặt lại",slate)
	sections[1].buttons=filters
	sections[2].buttons={shop.off,shop.localOnly,shop.related}
	for _,row in ipairs(sections) do
		row.label=text(scroll,"SectionLabel",0,0,290,23,row[1],11,lilac)
		row.buttons=row.buttons or {}
		for _,i in ipairs(row[2]) do
			local b=btn(scroll,"Category"..i,0,0,100,38,shop.groups[i][1],tile)
			shop.buttons[i]=b
			table.insert(row.buttons,b)
		end
	end
	function shop.fitSheet(w,h)
		place(menu,0,0,w,h)
		place(done,w-56,12,40,40)
		place(shop.reset,w-160,12,96,40)
		place(scroll,14,62,w-28,h-76)
		local wide=w>500
		local y=0
		for _,row in ipairs(sections) do
			local n=wide and (#row.buttons<=6 and 3 or 4) or 2
			local cell=(w-38-8*(n-1))/n
			place(row.label,4,y,w-42,24)
			y=y+29
			for i,b in ipairs(row.buttons) do
				local last=i==#row.buttons and i%n~=0
				local span=last and (n-i%n+1) or 1
				place(b,2+((i-1)%n)*(cell+8),y+math.floor((i-1)/n)*46,span*(cell+8)-8,39)
				b.TextSize=13
			end
			y=y+math.ceil(#row.buttons/n)*46+9
		end
		scroll.CanvasSize=UDim2.fromOffset(0,y+4)
	end
end
local extras=rect(panel,"Utilities",14,60,702,304,slate,26)
glass.panel(extras,.14)
local back=btn(extras,"Back",14,14,104,38,"")
text(back,"BackLabel",37,0,65,38,"Trở lại",13)
glass.icon(back,"back",-30,0)
local section=text(extras,"Section",145,12,180,38,"",17,ink)
local sys=rect(extras,"System",0,60,396,232)
local gfx=rect(extras,"Performance",0,60,396,232)
local toggle=btn(gfx,"Mode",0,0,190,42,"Bật giảm lag",accent)
local stats=text(gfx,"Stats",0,50,396,20,"",13,mint)
local profileLabel=text(gfx,"OptionsHeader",0,82,290,20,"CHI TIẾT MUỐN GIẢM",11,muted)
local options={}
for i,caption in ipairs({"Bóng đổ","Hiệu ứng","Trang trí"}) do
	options[i]={caption=caption,on=true,button=btn(gfx,"Option"..i,0,109,120,42,caption)}
	highlight(options[i].button,true)
end
local hint=text(gfx,"Hint",0,160,396,54,"Tự giảm viền sáng khi FPS thấp. Giữ chất liệu avatar.",13,muted)
hint.Font=Enum.Font.Gotham
hint.TextWrapped=true
glass.control=btn(gfx,"Quality",0,0,150,40,"Giao diện  ·  Tự động",slate)
glass.control.TextSize=13
glass.note=hint
glass.control.Activated:Connect(function()
	glass.mode=glass.mode%4+1
	glass.apply(glass.mode==2 or (glass.mode==1 and glass.light))
	if shop.persist then shop.persist() end
end)
glass.surface(input,.14,false)
shop.focusEdge=input:FindFirstChildOfClass("UIStroke")
input.Focused:Connect(function()
	glass.paint(shop.focusEdge,"Color",accent)
	shop.focusEdge.Transparency=.27
end)
local static=btn(sys,"Static",0,0,190,42,"Dáng tĩnh")
local photo=btn(sys,"Photo",0,0,200,42,"Ẩn menu để chụp ảnh",accent)
local timer=btn(sys,"Timer",0,0,190,42,"Ẩn trong 10s")
local log=text(sys,"Log",0,58,396,85,"",13,muted)
log.TextWrapped=true
log.TextYAlignment=Enum.TextYAlignment.Top
log.Font=Enum.Font.Gotham
local resetDock=btn(sys,"ResetDock",0,164,190,42,"Đặt lại nút")
local close=btn(sys,"Exit",0,164,190,42,"Đóng Studio",rgb(255,239,239))
glass.paint(close,"TextColor3",red)
resetDock.Activated:Connect(function() dock(14,84) end)
local footer=rect(panel,"Footer",14,321,600,34)
local dot=rect(footer,"Dot",0,17,7,7,mint,4)
local message=text(footer,"Status",15,0,480,34,"",13,muted)
message.Font=Enum.Font.Gotham
message.TextWrapped=true
local saveSet=btn(footer,"SaveSet",0,0,84,36,"Lưu bộ",tile)
local undo=btn(footer,"Undo",0,0,89,36,"")
glass.icon(undo,"reset",-26,0)
text(undo,"UndoLabel",32,0,54,40,"Về gốc",13)
local updateLine,layoutWidth,playerSearch=nil,490,false
do
	function glass.choose(darkMode,english)
		if darkMode~=glass.dark then glass.setTheme(darkMode) end
		glass.english=english
		for o,raw in pairs(glass.strings) do o.Text=glass.translate(raw) end
		input.PlaceholderText=glass.translate(playerSearch and "Tên hoặc @username" or "Tên, ID, @user")
		glass.say(glass.quickLang,english and "EN" or "VI")
		if shop.scaleLabel then shop.scaleLabel() end
		if shop.updateLanguage then shop.updateLanguage() end
		if shop.persist then shop.persist() end
	end
	glass.quickTheme.Activated:Connect(function() glass.choose(not glass.dark,glass.english) end)
	glass.quickLang.Activated:Connect(function() glass.choose(glass.dark,not glass.english) end)
end
function shop.placeSearch(width,users)
	local field=width-(users and 52 or 180)
	place(input,0,0,field,38)
	place(shop.erase,field-38,0,38,38)
	shop.syncField()
	place(search,field+8,0,44,38)
	place(sortButton,width-120,0,120,38)
end
-- The avatar and the selected product have independent, fixed positions.
shop.worn=btn(hero,"Wearing",0,0,138,34,"Đang mặc",tile)
shop.worn.TextSize=13
shop.selfState=btn(hero,"AvatarState",0,0,1,1,"Đang dựng mẫu 3D…",tile)
shop.selfState.BackgroundTransparency=1
shop.selfState.TextSize=12
shop.selfState.TextWrapped=true
shop.selfView=ui("ViewportFrame",hero,{Name="CurrentLook",BackgroundTransparency=1,BorderSizePixel=0,
	Active=true,LightColor=rgb(255,250,242),Ambient=rgb(193,193,193),LightDirection=Vector3.new(-.4,-.55,.8)})
shop.selfView.Visible=false
shop.tray=rect(footer,"Layers",0,0,206,40)
shop.icons={}
shop.layerLabels={Shirt="Áo",Pants="Quần",FaceAccessory="Kính",HairAccessory="Tóc",
	TShirt="Áo in",ShirtAccessory="Áo 3D",PantsAccessory="Quần 3D",JacketAccessory="Áo khoác",
	Hat="Mũ",BackAccessory="Lưng",NeckAccessory="Cổ",Shoes="Giày",Face="Mặt",Head="Đầu"}
for i=1,4 do
	local b=btn(shop.tray,"Layer"..i,0,2,76,36,"",slate)
	b.TextSize=12
	b.Visible=false
	shop.icons[i]={button=b}
end
function shop.placeLayers(width)
	local x=0
	for _,item in ipairs(shop.icons) do
		local w=math.clamp(24+8*(utf8.len(item.button.Text) or 6),58,99)
		item.button.Visible=item.entry~=nil and x+w<=width
		if item.button.Visible then
			place(item.button,x,2,w,36)
			x+=w+6
		end
	end
end
function shop.heroLayout()
	local tall=shop.tall
	local both=shop.inspect.Visible and shop.splitButton.Visible
	glass.say(shop.inspect,both and "3D" or "Phòng thử 3D")
	caption.Visible=false
	title.TextWrapped=false
	title.TextSize=tall and 13 or 14
	if tall then
		place(shop.selfView,6,5,126,122)
		place(shop.worn,9,131,121,36)
		place(heroImg,139,13,43,43)
		place(title,187,11,116,25)
		place(price,187,37,116,19)
		place(shop.inspect,144,82,both and 66 or 200,36)
		place(shop.splitButton,both and 216 or 144,82,both and 128 or 200,36)
	else
		place(shop.selfView,8,50,204,152)
		place(shop.worn,12,10,146,40)
		place(heroImg,12,252,42,42)
		place(title,61,249,146,24)
		place(price,61,274,146,18)
		place(shop.inspect,12,205,both and 66 or 196,36)
		place(shop.splitButton,both and 84 or 12,205,both and 124 or 196,36)
	end
	shop.selfState.Size=shop.selfView.Size
	shop.selfState.Position=shop.selfView.Position
	if shop.second.Visible then
		place(heroImg,tall and 136 or 10,tall and 11 or 250,30,30)
		place(shop.second,tall and 152 or 26,tall and 29 or 268,28,28)
	end
	if not heroImg.Visible and title.Visible then
		place(title,tall and 145 or 14,tall and 12 or 249,tall and 155 or 192,24)
		place(price,tall and 145 or 14,tall and 38 or 274,tall and 155 or 192,18)
	end
	if shop.framePortrait then shop.framePortrait() end
	if shop.selfView.Parent~=hero then shop.layoutName() end
end
local function fit()
	glass.stopDock()
	drag=nil
	dock(buttonX,buttonY)
	local size=gui.AbsoluteSize
	local tall=size.Y>size.X
	local anchor=math.floor(grid.CanvasPosition.Y/scale.Scale/rowH+.001)*columns
	shop.resizing=true
	local w,h=tall and 386 or 766,tall and 696 or 484
	local rw=tall and 354 or 498
	panel.Size=UDim2.fromOffset(w,h)
	wardrobe.Size=panel.Size
	scale.Scale=math.clamp(math.min((size.X-12)/w,(size.Y-12)/h,1.25)*(glass.size or 1),.25,1.25)
	if glass.openTween then glass.openTween:Cancel() glass.openTween=nil end
	glass.baseScale=scale.Scale
	if shop.fitExtra then shop.fitExtra(w,h,rw) end
	glass.w,glass.h=w*scale.Scale,h*scale.Scale
	for i,shadow in ipairs(glass.shadows) do
		local expand=({2,8,17})[i]
		shadow.Size=UDim2.fromOffset((w+expand)*scale.Scale,(h+expand)*scale.Scale)
		shadow:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,(30+expand*.5)*scale.Scale)
	end
	glass.moveMenu(0,0)
	place(glass.brandName,64,10,tall and 102 or 218,24)
	glass.brandName.TextSize=tall and 13 or 19
	place(glass.source,65,32,100,16)
	place(glass.handle,0,0,tall and 166 or w-430,60)
	place(glass.quickTheme,tall and 168 or w-414,12,38,40)
	place(glass.quickLang,tall and 209 or w-369,12,40,40)
	place(hide,w-54,12,38,40)
	place(settings,tall and 292 or w-148,12,tall and 37 or 86,40)
	place(graphics,tall and 252 or w-254,12,tall and 37 or 98,40)
	glass.settingsIcon.Visible=tall
	glass.gfxIcon.Visible=tall
	glass.say(graphics,tall and "" or "Giảm lag")
	glass.say(settings,tall and "" or "Cài đặt")
	glass.quickTheme:FindFirstChildOfClass("Frame").Position=UDim2.fromOffset(10,11)
	place(badge,w-325,16,64,32)
	badge.TextSize=11
	badge.Visible=not tall
	shop.tall=tall
	if tall then
		place(hero,16,64,354,176)
		place(favorite,304,10,40,40)
		place(caption,146,14,150,28)
		place(title,146,48,194,42)
		place(price,146,92,194,22)
		place(wearButton,144,128,104,38)
		place(shuffle,254,128,90,38)
		title.TextSize=16
	else
		place(hero,16,64,220,356)
		place(favorite,166,10,40,40)
		place(caption,16,16,144,26)
		place(title,14,232,192,42)
		place(price,14,276,192,20)
		place(wearButton,12,302,102,42)
		place(shuffle,120,302,88,42)
		title.TextSize=17
	end
	place(shop.blank,tall and 16 or 252,tall and 396 or 204,rw,tall and 230 or 208)
	shop.blank.ZIndex=3
	local cx,cy=rw/2,tall and 115 or 104
	place(shop.blankIcon,cx-20,cy-88,40,40)
	place(shop.blankTitle,cx-106,cy-40,212,32)
	place(shop.blankAction,cx-85,cy+46,170,44)
	shop.heroLayout()
	place(right,tall and 16 or 252,tall and 254 or 64,rw,tall and 380 or 356)
	layoutWidth=rw
	place(shop.track,0,0,rw,42)
	local cw=(rw-8)/3
	for i,b in ipairs(nav) do
		place(b,4+(i-1)*cw,4,cw,34)
	end
	for i,b in ipairs(shelves) do
		local sw=(rw-18)/4
		b.TextSize=tall and 12 or 13
		place(b,(i-1)*(sw+6),0,sw,38)
	end
	if shop.shelfGlass.button then shop.seek(shop.shelfGlass,shop.shelfGlass.button,false) end
	place(closet,0,50,rw,tall and 330 or 306)
	place(strip,0,46,rw,36)
	shop.placeSearch(rw,playerSearch)
	shop.fitSheet(w,h)
	columns=tall and 3 or 4
	rowH=tall and 124 or 112
	cardW=(rw-12-(columns-1)*8)/columns
	shop.gridHeight=tall and 284 or 260
	shop.width=rw
	shop.revealGroup()
	gridH=shop.gridHeight-(strip.Visible and 42 or 0)
	place(grid,0,strip.Visible and 88 or 46,rw,gridH)
	place(empty,12,cy-1,rw-24,38)
	for _,c in ipairs(cards) do
		place(c.pic,(cardW-82)/2,3,82,rowH-49)
		place(c.title,10,rowH-47,cardW-20,18)
		place(c.cost,10,rowH-29,cardW-20,16)
	end
	local ew=tall and 354 or 552
	place(extras,(w-ew)/2,(h-328)/2,ew,328)
	local content=ew-36
	local half=(content-10)/2
	place(back,18,16,106,38)
	place(section,136,16,ew-154,38)
	place(sys,18,72,content,238)
	place(gfx,18,72,content,238)
	place(toggle,0,0,content,44)
	place(stats,0,50,content,22)
	place(profileLabel,0,82,content,18)
	for i,v in ipairs(options) do place(v.button,(i-1)*(content+10)/3,108,(content-20)/3,42) end
	place(glass.control,0,162,content,42)
	place(hint,0,208,content,32)
	hint.TextSize=12
	place(static,0,0,half,40)
	place(timer,half+10,0,half,40)
	place(photo,0,47,content,40)
	log.Visible=false
	place(resetDock,0,196,half,42)
	place(close,half+10,196,half,42)
	place(footer,16,h-52,w-32,40)
	place(message,14,0,w-(saveSet.Visible and 234 or 146),40)
	place(saveSet,w-216,0,88,40)
	place(undo,w-120,0,88,40)
	if shop.footerLayout then shop.footerLayout(w) end
	if shop.fitStudio then shop.fitStudio(w,h) end
	shop.panelWidth=w
	if updateLine then updateLine() end
	if draw then
		grid.CanvasPosition=Vector2.new(0,math.max(0,math.floor(anchor/columns)*rowH*scale.Scale))
		draw()
	end
	shop.resizing=false
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local closing,finished=false,false
shop.resize=fit
local detail="Chỉ hiển thị trên máy bạn. Giá có sẵn là giá tham khảo. Không phát sinh giao dịch."
local function status(s,err)
	-- Inline feedback only. No overlay or timed notices.
	if err then shop.tray.Visible=false message.Visible=true dot.Visible=true end
	glass.say(message,s)
	glass.paint(dot,"BackgroundColor3",err and red or mint)
	glass.paint(message,"TextColor3",err and red or muted)
end
local function issue(step,err)
	detail="["..step.."] "..tostring(err)
	glass.say(log,detail)
	warn("Avatar Studio "..detail)
	if detail:find("Mẫu R15 không có",1,true) then
		status("Không dựng được mẫu R15 · Thử lại",true)
	elseif detail:find("Không đọc được dữ liệu",1,true) then
		status("Roblox chưa trả về bộ này · Thử lại",true)
	else status(step.." · Không tải được",true) end
end
glass.say(log,detail)
local featured={
	{id=192,outfit=131929437,title="Korblox Deathspeaker",price=17000},
	{id=345,outfit=320978073,title="Wanted Desperado",price=800},
	{id=202,outfit=131929449,title="Walking Fred",price=600},
	{id=294,outfit=131929558,title="Mummy",price=175},
	{id=311,outfit=131929576,title="Robloxian 2.0",price=175},
	{id=301,outfit=131929566,title="The Katana Kid",price=600},
	{id=302,outfit=131929567,title="Thane of the Fen",price=700},
	{id=303,outfit=131929568,title="Magnabot",price=350},
	{id=304,outfit=131929569,title="CoolKid McAwesome",price=175},
	{id=305,outfit=131929570,title="Spaceman",price=300},
	{id=306,outfit=131929571,title="Pirate Swashbuckler",price=400},
	{id=307,outfit=131929572,title="Tentacled Alien",price=175},
	{id=308,outfit=131929573,title="Action Figure",price=175},
	{id=309,outfit=131929574,title="Bear Suit",price=175},
	{id=310,outfit=131929575,title="Mr. Roboto",price=500},
	{id=316,outfit=146986147,title="Typhinius the Gatekeeper",price=1000},
	{id=346,outfit=320983117,title="Barb the Barbarian",price=800},
	{id=347,outfit=320988137,title="Knight of Splintered Skies Ascendant",price=1200},
	{id=348,outfit=320993170,title="Warhound Class B-1",price=800},
	{id=349,outfit=320998366,title="Police Officer Nash",price=500},
	{id=350,outfit=321004138,title="Dark Age Apprentice",price=600},
	{id=351,outfit=321009988,title="Dr. Lauren, Artifact Excavator",price=500},
	{id=352,outfit=321311535,title="Bionic Ninja",price=550},
	{id=353,outfit=321308434,title="Skelly",price=250},
	{id=354,outfit=321306241,title="Knight of Chivalry",price=500},
	{id=355,outfit=321300926,title="Elf Guardian of the Northern Border",price=500}
}
local request,wearID,loading=0,0,false
local preview
local show,fetch
local selected=featured[1]
local pinned,visible,history={},{},{}
local forceStatic=false
local tab,category,shelf="catalog",1,1
local pages,busy,failed,query=nil,false,false,""
local results,seen={},{}
local function thumbnail(e)
	if e.saved then return "" end
	if e.art then return e.art end
	if e.account then return "rbxthumb://type=Avatar&id="..e.account.."&w=420&h=420" end
	if e.directOutfit then return "rbxthumb://type=Outfit&id="..e.outfit.."&w=150&h=150" end
	if e.assetId then return "rbxthumb://type=Asset&id="..e.assetId.."&w=150&h=150" end
	if e.bundleId then return "rbxthumb://type=BundleThumbnail&id="..e.bundleId.."&w=150&h=150" end
	if e.userId then return "rbxthumb://type=Avatar&id="..e.userId.."&w=150&h=150" end
	return "rbxthumb://type=BundleThumbnail&id="..e.id.."&w=150&h=150"
end
local function canLoad()
	return tab=="catalog" and not shop.split and (failed or (pages and not pages.IsFinished))
end
local function scrollY()
	return math.max(0,grid.CanvasPosition.Y/scale.Scale)
end
local drawing=false
local lastRow=-1
function shop.drawCards()
	local rows=math.ceil(#visible/columns)
	local first=math.max(0,math.floor(scrollY()/rowH+.001)-1)
	lastRow=first
	local pos=first*columns
	if tab=="picks" and shop.reusePortraits then shop.reusePortraits(pos) end
	shop.tick.Visible=false
	local budget=columns*(math.ceil(gridH/rowH)+3)
	for i,c in ipairs(cards) do
		local idx=i+pos
		local e=i<=budget and visible[idx] or nil
		c.button.Visible=e~=nil
		c.second.Visible=e~=nil and e.mix==true
		if c.second.Visible then
			place(c.pic,7,3,54,rowH-58)
			place(c.second,cardW-57,13,50,rowH-60)
			c.second.Image=thumbnail(e.items[2])
		else
			place(c.pic,(cardW-82)/2,3,82,rowH-49)
			if c.second.Image~="" then c.second.Image="" end
		end
		if not e and c.id then c.pic.Image="" c.id=nil end
		local pending=tab=="catalog" and busy and #visible==0 and i<=columns*2
		if c.skeleton then c.skeleton.Visible=pending end
		if pending and c.skeleton then
			place(c.skeleton,2+((i-1)%columns)*(cardW+8),2+math.floor((i-1)/columns)*rowH,cardW,rowH-8)
		end
		c.entry=e
		local outfit=e and e.saved
		local community=e and e.community and tab=="catalog" and shop.group==47
		c.pic.Visible=not outfit
		c.cost.Visible=not outfit and not community
		c.title.TextXAlignment=community and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
		local inset=community and 6 or 10
		place(c.title,inset,(outfit or community) and rowH-31 or rowH-47,cardW-2*inset,18)
		if community then place(c.pic,7,4,cardW-14,rowH-37) end
		if shop.cardPortrait then
			local y=math.floor((idx-1)/columns)*rowH-scrollY()
			shop.cardPortrait(c,y+rowH>0 and y<gridH and e or nil)
		end
		if e then
			place(c.button,2+((idx-1)%columns)*(cardW+8),2+math.floor((idx-1)/columns)*rowH,cardW,rowH-8)
			local picked=selected.id==e.id
			c.edge.Enabled=picked or not glass.light
			glass.paint(c.edge,"Color",picked and accent or glass.white)
			c.edge.Transparency=picked and .065 or .83
			c.edge.Thickness=picked and 1.45 or .72
			c.button.BackgroundTransparency=picked and .035 or .245
			if picked then
				shop.tick.Position=UDim2.fromOffset(2+((idx-1)%columns)*(cardW+8)+cardW-26,8+math.floor((idx-1)/columns)*rowH)
				shop.tick.Visible=true
			end
			if c.id~=e.id then
				c.id=e.id
				c.pic.Image=thumbnail(e):gsub("&w=150&h=150","&w=420&h=420")
			end
			c.title.Text=shop.name(e)
			glass.paint(c.title,"TextColor3",ink)
			local worn=shop.active(e,preview)
			local simulated=preview and tab=="picks" and shelf==4
			local owned=glass.english and "Owned · Sim" or "Đã sở hữu · Thử"
			glass.say(c.cost,simulated and owned or (worn and "Đang mặc" or shop.label(e)))
			glass.paint(c.cost,"TextColor3",worn and mint or muted)
			c.cost.Font=worn and Enum.Font.GothamBold or Enum.Font.Gotham
			c.star.Visible=not outfit and pinned[e.id]~=nil
		end
	end
	local load=canLoad() or (busy and tab=="catalog" and not shop.split)
	more.Visible=load and (#visible>0 or not busy) or false
	glass.say(more,busy and "Đang tải…" or (failed and "Thử lại" or "Xem thêm"))
	place(more,2,rows==0 and 140 or rows*rowH+3,columns*(cardW+8)-8,38)
	local height=rows*rowH+(more.Visible and 48 or 0)
	if shop.canvasHeight~=height then
		shop.canvasHeight=height
		grid.CanvasSize=UDim2.fromOffset(0,height)
	end
	grid.Visible=#visible>0 or (busy and tab=="catalog")
	empty.Visible=#visible==0 and not (busy and tab=="catalog")
end
draw=function()
	if drawing or not closet.Visible then return end
	drawing=true
	local ok,reason=pcall(shop.drawCards)
	drawing=false
	if not ok then
		grid.Visible=false
		issue("Tủ đồ",reason)
	end
end
function shop.updateEmpty()
	glass.say(shop.blankAction,tab=="catalog" and (failed and "Thử lại" or "Xóa bộ lọc") or (tab=="server" and input.Text~="" and "Xem tất cả" or "Mở Catalog"))
end
function shop.name(e)
	if e.component or (e.saved and not e.custom) then return glass.translate(e.title) end
	return e.title
end
local function refresh(starting)
	shop.splitButton.Visible=tab=="catalog" and (shop.split~=nil or type(selected.id)=="number" or selected.bundleId~=nil or selected.assetId~=nil)
	glass.say(shop.splitButton,shop.split and "Trở lại" or (selected.assetId and "Tương tự" or "Tách bộ"))
	local noMatch=#visible==0
	hero.Visible=true
	shop.blank.Visible=noMatch and not ((busy or starting) and tab=="catalog")
	if noMatch then
		local waiting=tab=="catalog" and (busy or starting)
		glass.say(shop.blankTitle,waiting and "Catalog" or (tab=="picks" and "Tủ đồ" or (tab=="server" and "Máy chủ" or "Chưa có kết quả")))
		shop.blankAction.Visible=not waiting
		shop.updateEmpty()
	end
	title.Text=shop.name(selected)
	local thumb=thumbnail(selected)
	thumb=thumb:gsub("&w=150&h=150","&w=420&h=420")
	heroImg.Image=thumb
	shop.second.Visible=selected.mix==true
	shop.second.Image=selected.mix and thumbnail(selected.items[2]):gsub("&w=150&h=150","&w=420&h=420") or ""
	if preview and tab=="picks" and shelf==4 then
		price.TextSize=11
		glass.say(price,glass.english and "Owned · Simulation" or "Đã sở hữu · Mô phỏng")
	else
		price.TextSize=12
		glass.say(price,selected.community and shop.active(selected,preview) and "Đang mặc" or shop.label(selected))
	end
	local saved=pinned[selected.id]~=nil
	glass.paint(favorite,"BackgroundColor3",saved and accent or glass.white)
	favorite.BackgroundTransparency=saved and 0 or .10
	glass.tint(shop.bookmark,saved and glass.white or ink)
	local on=shop.active(selected,preview)
	local emote=selected.kind=="EmoteAnimation"
	local docked=emote and pinned[selected.id] and pinned[selected.id].quick
	glass.say(shuffle,emote and (docked and "Bỏ ghim" or "Ghim Emote") or "Ngẫu nhiên")
	shop.inspect.Visible=not loading
	shop.splitButton.Visible=not noMatch and shop.splitButton.Visible
	for _,o in ipairs({title,price,heroImg,wearButton,shuffle,favorite}) do o.Visible=not noMatch end
	if noMatch then shop.second.Visible=false end
	if selected.saved then heroImg.Visible=false favorite.Visible=false end
	if selected.community and on then heroImg.Visible=false end
	shop.heroLayout()
	if shop.reconcile and not closing then shop.reconcile() end
	saveSet.Visible=shop.disk==true and preview~=nil and not pinned[preview.savedKey] and not loading and wardrobe.Visible
	if shop.footerLayout then shop.footerLayout(shop.panelWidth) else message.Size=UDim2.fromOffset(shop.panelWidth-(saveSet.Visible and 234 or 146),40) end
	glass.say(caption,on and "Đang mặc" or (selected.kind and shop.types[selected.kind][2] or ((selected.userId or selected.account) and "Người chơi" or "Bộ trang phục")))
	glass.say(wearButton,loading and "Đang tải…" or (on and (emote and "Dừng" or "Tháo") or (selected.userId and "Sao chép" or (selected.kind=="EmoteAnimation" and "Phát thử" or "Mặc ngay"))))
	glass.paint(wearButton,"TextColor3",(loading or on) and ink or slate)
	glass.paint(wearButton,"BackgroundColor3",loading and tile or (on and slate or accent))
	draw()
end
local function render(entries,reset,starting)
	visible=entries
	if reset then grid.CanvasPosition=Vector2.new(0,0) end
	refresh(starting)
end
local function selectEntry(e)
	if not e or closing then return end
	if tab=="catalog" and type(e.id)=="number" and e.outfit then shop.lastBody=e.id end
	selected=e
	refresh()
	status(e.title.." · "..shop.label(e))
end
for _,c in ipairs(cards) do
	local slot=c
	local pressed
	slot.button.InputBegan:Connect(function(event)
		if event.UserInputType==touch or event.UserInputType==mouse then pressed=slot.entry end
	end)
	glass.tap(slot.button,function()
		if slot.button.Visible and slot.button.Parent==grid and (not pressed or pressed==slot.entry) then selectEntry(slot.entry) end
		pressed=nil
	end)
end
-- Maintain the user's own wheel underneath the session's pinned shortcuts.
function shop.shortcuts()
	local rows={}
	for _,entry in pairs(pinned) do
		if entry.quick and entry.kind=="EmoteAnimation" and entry.assetId then table.insert(rows,entry) end
	end
	table.sort(rows,function(a,b)
		local x,y=a.pinOrder or 0,b.pinOrder or 0
		if x~=y then return x>y end
		if a.title~=b.title then return a.title<b.title end
		return a.assetId<b.assetId
	end)
	return rows
end
function shop.restoreWheel()
	local saved=shop.wheel
	if not saved then return end
	shop.wheel=nil
	pcall(function()
		saved.live:SetEmotes(saved.list)
		saved.live:SetEquippedEmotes(saved.equipped)
	end)
end
function shop.syncWheel()
	local char=player.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local live=hum and hum:FindFirstChildOfClass("HumanoidDescription")
	local rows=shop.shortcuts()
	local copied=preview and preview.source and preview.source.wheel
	if closing or not live or (#rows==0 and not copied) then shop.restoreWheel() return false end
	if shop.wheel and shop.wheel.live~=live then shop.restoreWheel() end
	local ok=pcall(function()
		if not shop.wheel then
			shop.wheel={live=live,list=live:GetEmotes(),equipped=live:GetEquippedEmotes()}
		end
		local saved=shop.wheel
		local list=table.clone(saved.list)
		local slots,used={},{}
		for _,e in ipairs(rows) do
			if #slots==8 then break end
			if not used[e.assetId] then
				local name=e.title
				if name=="" or list[name] then name="BX "..tostring(e.assetId) end
				list[name]={e.assetId}
				table.insert(slots,name)
				used[e.assetId]=true
			end
		end
		local function append(set)
			local ordered={}
			for i,slot in ipairs(set.equipped) do
				if type(slot)=="table" then ordered[slot.Slot or i]=slot.Name
				else ordered[i]=slot end
			end
			for i=1,8 do
				local name=ordered[i]
				if #slots==8 then return end
				local ids=set.list[name]
				if ids and ids[1] and not used[ids[1]] then
					local label=name
					if list[label] and list[label][1]~=ids[1] then label="BX "..tostring(ids[1]) end
					list[label]=ids
					table.insert(slots,label)
					used[ids[1]]=true
				end
			end
		end
		if copied then append(copied) end
		append(saved)
		live:SetEmotes(list)
		live:SetEquippedEmotes(slots)
	end)
	if not ok then shop.restoreWheel() end
	return ok
end
shuffle.Activated:Connect(function()
	if selected.kind=="EmoteAnimation" then
		local e=pinned[selected.id] or table.clone(selected)
		e.quick=not e.quick
		if e.quick then
			shop.order=(shop.order or 0)+1
			e.pinOrder=shop.order
		end
		pinned[e.id]=e
		local ready=shop.syncWheel()
		refresh()
		shop.persist()
		if not e.quick then status(glass.english and "Unpinned" or "Đã bỏ ghim")
		elseif ready then status(glass.english and "Roblox wheel updated" or "Đã ghim vào vòng Roblox")
		else status(glass.english and "Wheel unavailable" or "Chưa mở được vòng Roblox",true) end
		return
	end
	if tab=="catalog" and shop.group==48 and shop.randomStyle then shop.randomStyle() return end
	if #visible==0 then status("Chưa có mẫu để chọn.") return end
	local list=visible
	local i=math.random(#list)
	if list[i].id==selected.id and #list>1 then i=i%#list+1 end
	selectEntry(list[i])
end)
-- Use the animation objects supplied with the generated rig. Catalog asset IDs
-- can refer to packages rather than clips. Never target the player's Animator.
function shop.motionFields(p,desc)
	p.fields={}
	p.mood=desc.MoodAnimation and desc.MoodAnimation>0
	for _,s in ipairs(shop.states) do
		local id=desc[s[1].."Animation"]
		if id and id>0 then p.fields[s[1]]=id end
	end
	for _,e in ipairs(p.items) do
		if e.kind=="EmoteAnimation" then p.emote=e.assetId end
		if e.kind=="Animations" or e.kind:match("Animation$") then p.motion=true end
	end
	if not p.original and next(p.fields) then p.motion=true end
end
function shop.motionSetup(p,model,rig)
	local clips={}
	p.clips=clips
	p.tracks={}
	p.errors={}
	p.actor=rig
	p.animator=rig:FindFirstChildOfClass("Animator") or Instance.new("Animator",rig)
	for _,obj in ipairs(model:GetDescendants()) do
		if obj:IsA("Animation") and obj.AnimationId~="" then
			local parentName=obj.Parent.Name:lower()
			if p.mood and (parentName=="mood" or obj.Name:lower()=="moodanim") then
				p.moodClip=obj.AnimationId
			end
			for _,s in ipairs(shop.states) do
				local key=s[1]
				if parentName==key:lower() or obj.Name:lower()==key:lower().."anim" then
					if not clips[key] or obj.Name=="Animation1" then clips[key]=obj.AnimationId end
				end
			end
		end
	end
end
function shop.playMood(p)
	if not p.moodClip then return end
	-- Only use a resolved face clip supplied by the rig, never a catalog wrapper.
	pcall(function()
		local anim=Instance.new("Animation")
		anim.AnimationId=p.moodClip
		anim.Parent=p.model
		local track=p.animator:LoadAnimation(anim)
		p.tracks.Mood=track
		track.Looped=true
		track:Play(.15)
	end)
end
function shop.stopTrack(track)
	if track then pcall(function() track:Stop(.12) end) end
end
function shop.endMotion(p)
	p.ended=true
	for _,track in pairs(p.tracks or {}) do
		shop.stopTrack(track)
		pcall(function() track:Destroy() end)
	end
end
function shop.movement(p)
	if forceStatic then return nil end
	local h=p.humanoid
	if not h then return "Idle" end
	local state=h:GetState().Name
	if state=="Jumping" then return "Jump" end
	if state=="Freefall" then return "Fall" end
	if state=="Climbing" then return "Climb" end
	if state=="Swimming" then return "Swim" end
	if state=="Seated" or state=="Dead" or state=="PlatformStanding" then return nil end
	if h.MoveDirection.Magnitude>.05 then
		local vel=p.root.AssemblyLinearVelocity
		local speed=math.sqrt(vel.X*vel.X+vel.Z*vel.Z)
		if speed>=10 and p.fields.Run then return "Run" end
		if p.fields.Walk then return "Walk" end
		return "Run"
	end
	if p.emote then return "Emote" end
	return "Idle"
end
function shop.motionError(p,key)
	if p.ended or p.errors[key] then return end
	p.errors[key]=true
	shop.stopTrack(p.tracks[key])
	if p.current~=key then return end
	if key=="Emote" and not p.notice then
		if preview==p and selected.kind=="EmoteAnimation" then refresh() end
		status(glass.english and "Emote unavailable · Try another" or "Không tải được Emote · Thử động tác khác",true)
		return
	end
	if p.notice then p.notice("Roblox chưa phát được động tác này.")
	else status("Chưa phát được "..key.." · Giữ dáng gốc",true) end
end
-- EmoteAnimation is a catalog container. Only read the Animation URI from
-- an unparented asset. Never mount the container or run any of its scripts.
shop.emoteClips={}
function shop.emoteClip(id)
	if shop.emoteClips[id] then return shop.emoteClips[id] end
	local ok,roots=pcall(function() return game:GetObjects("rbxassetid://"..id) end)
	if not ok or type(roots)~="table" then return end
	local uri
	local function inspect(obj)
		if uri or not obj:IsA("Animation") then return end
		local value=obj.AnimationId
		local n=value:match("^rbxassetid://(%d+)$") or value:match("[?&]id=(%d+)")
		if n and tonumber(n)>0 and tonumber(n)~=id then uri="rbxassetid://"..n end
	end
	for _,root in ipairs(roots) do
		pcall(function()
			inspect(root)
			for _,obj in ipairs(root:GetDescendants()) do inspect(obj) end
		end)
		root:Destroy()
	end
	shop.emoteClips[id]=uri
	return uri
end
function shop.startEmote(p,seq)
	local id=p.emote
	local name="BhubPreview"
	local function cancelled()
		return p.ended or seq~=p.sequence or p.errors.Emote
	end
	local function accept(track)
		if not track then return false end
		if cancelled() then shop.stopTrack(track) track:Destroy() return true end
		p.tracks.Emote=track
		track.Looped=true
		return true
	end
	-- A generated rig normally has no active Animate script. Prefer loading
	-- the actual clip through its own Animator, with Roblox playback as fallback.
	local uri=shop.emoteClip(id)
	if cancelled() then return end
	if uri then
		local anim=Instance.new("Animation")
		anim.AnimationId=uri
		anim.Parent=p.model
		local ok,track=pcall(function() return p.animator:LoadAnimation(anim) end)
		anim:Destroy()
		if ok and track then
			if cancelled() then track:Destroy() return end
			if pcall(function() track:Play(.12) end) then accept(track) return end
			track:Destroy()
		end
	end
	if cancelled() then return end
	local before={}
	for _,t in ipairs(p.animator:GetPlayingAnimationTracks()) do before[t]=true end
	local played=p.actor:PlayEmoteAsync(name)
	if not played then
		if not cancelled() then shop.motionError(p,"Emote") end
		return
	end
	if typeof(played)=="Instance" and played:IsA("AnimationTrack") then accept(played) return end
	for _=1,8 do
		if cancelled() then return end
		for _,track in ipairs(p.animator:GetPlayingAnimationTracks()) do
			if not before[track] and track~=p.tracks.Mood and accept(track) then return end
		end
		run.Heartbeat:Wait()
	end
	if not cancelled() then shop.motionError(p,"Emote") end
end
function shop.playMotion(p,key,dt)
	if not p.animator then return false end
	if key~=p.current then
		shop.stopTrack(p.tracks[p.current])
		p.current=key
		p.waiting=0
		p.sequence=(p.sequence or 0)+1
		if key and not p.errors[key] then
			local seq=p.sequence
			if key=="Emote" and not p.tracks[key] then
				task.defer(function()
					if p.ended or seq~=p.sequence then return end
					local ok=pcall(shop.startEmote,p,seq)
					if not ok and seq==p.sequence then shop.motionError(p,key) end
				end)
			elseif p.tracks[key] or p.clips[key] or p.fields[key] then
				local ok=pcall(function()
					local track=p.tracks[key]
					if not track then
						local anim=Instance.new("Animation")
						anim.AnimationId=p.clips[key] or ("rbxassetid://"..p.fields[key])
						anim.Parent=p.model
						track=p.animator:LoadAnimation(anim)
						p.tracks[key]=track
					end
					track.Looped=true
					track:Play(.12)
				end)
				if not ok then shop.motionError(p,key) end
			else
				return false
			end
		end
	end
	if not key or p.errors[key] then return false end
	local track=p.tracks[key]
	if track and track.Length>0 and track.IsPlaying then return true end
	if track or key=="Emote" then
		p.waiting=p.waiting+(dt or 0)
		if p.waiting>5 then shop.motionError(p,key) end
	end
	return false
end

function shop.releaseClassic(p)
	for _,v in ipairs(p.clothing or {}) do
		pcall(function()
			if v.obj.Parent==v.owner and v.obj[v.key]==v.url then
				if v.created then v.obj:Destroy() else v.obj[v.key]=v.old end
			end
		end)
	end
	p.clothing=nil
end
local function dispose(p)
	if not p then return end
	shop.releaseFit(p)
	shop.endMotion(p)
	shop.dropScene(p)
	if p.binding then run:UnbindFromRenderStep(p.binding) end
	for _,c in ipairs(p.connections) do c:Disconnect() end
	for part,old in pairs(p.hidden) do
		pcall(function()
			if part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=old end
		end)
	end
	shop.releaseClassic(p)
	if p.base then p.base:Destroy() end
	if p.resolved then p.resolved:Destroy() end
	if p.portrait then p.portrait:Destroy() end
	if p.model then p.model:Destroy() end
	if p.layer then p.layer:Destroy() end
end
local resumeLook
-- Keep one original description for the entire try-on session. A preview
-- never owns or destroys the real character, its motors or its camera.
function shop.writeAvatar(session,d)
	local ok,result=pcall(function()
		if session.server then return studioApply(session.char,d) end
		session.actor:ApplyDescriptionResetAsync(d or session.base)
		return true
	end)
	return ok and result==true
end
function shop.restoreAvatar()
	local a=shop.applied
	if not a then return true end
	if a.busy then a.cancel=true return true end
	a.busy=true
	local ok=a.char~=player.Character or not a.actor.Parent or shop.writeAvatar(a,nil)
	a.busy=false
	if ok then
		if shop.applied==a then shop.applied=nil end
		a.base:Destroy()
	end
	return ok
end
function shop.tryAvatar(p,d,stale)
	local h=p.char:FindFirstChildOfClass("Humanoid")
	if not h or shop.denied==h then return false end
	local supported,method=pcall(function() return h.ApplyDescriptionResetAsync end)
	if not supported or not method then return false end
	local a=shop.applied
	if not a then
		if preview and preview.native then return false end
		shop.restoreWheel()
		a={actor=h,char=p.char,base=h:GetAppliedDescription(),server=studioApply~=nil}
		shop.applied=a
	end
	assert(a.actor==h and not a.busy)
	a.busy=true
	local ok=shop.writeAvatar(a,d)
	a.busy=false
	if a.cancel or stale() then shop.restoreAvatar() return true end
	if not ok then
		if preview and preview.applied then
			a.busy=true
			local rolledBack=shop.writeAvatar(a,preview.resolved)
			a.busy=false
			if a.cancel or stale() or not rolledBack then shop.restoreAvatar() end
			error("Không áp dụng được bộ mới")
		end
		shop.applied=nil
		a.base:Destroy()
		shop.denied=h
		return false
	end
	p.applied,p.native=true,true
	p.rig=a.server and "Studio · Humanoid" or "Humanoid"
	return true
end
local function clearPreview(removing)
	if shop.closeRoom then shop.closeRoom() end
	if shop.releaseName and shop.selfView.Parent~=hero and not closing then shop.dismiss() end
	resumeLook=nil
	wearID=wearID+1
	loading=false
	if shop.applied then
		loading=true
		local restored=shop.restoreAvatar()
		loading=false
		if not restored then status("Chưa khôi phục được · Thử lại",true) return false end
	end
	dispose(preview)
	preview=nil
	if closing then return end
	if not removing then shop.syncWheel() end
	if tab=="picks" and shelf==4 then shop.collection() else refresh() end
end
-- A bundle may list both the original outfit and a head-only conversion.
-- Reconcile limb IDs before the result becomes a wearable base.
shop.bodyKeys={"Torso","LeftArm","RightArm","LeftLeg","RightLeg"}
function shop.hasBody(d)
	for _,key in ipairs(shop.bodyKeys) do
		if (d[key] or 0)>0 then return true end
	end
	return false
end
function shop.readBody(entry)
	local id=entry.bundleId or entry.id
	local parts,candidates,seen={},{},{}
	local function outfit(n)
		n=tonumber(n)
		if n and n>0 and not seen[n] then
			seen[n]=true
			candidates[#candidates+1]=n
		end
	end
	local function member(kind,n)
		if not n then return end
		if kind=="UserOutfit" or kind==0 then outfit(n) return end
		local key=shop.assetType(kind)
		if key=="DynamicHead" then key="Head" end
		if key=="TShirt" then key="GraphicTShirt" end
		if key then parts[key]=tonumber(n) end
	end
	local function decode(list)
		for _,v in ipairs(list or {}) do
			local t=v.Type or v.type
			member(t=="UserOutfit" and t or v.AssetType or v.assetType or v.AssetTypeId,v.Id or v.id)
		end
	end
	outfit(entry.outfit)
	decode(entry.bundled)
	if not shop.hasBody(parts) and type(id)=="number" then
		local line=shop.index:match("\nb[15]|"..id.."|%d+|%d+|%d+|([^|]+)|")
			or shop.index:match("^b[15]|"..id.."|%d+|%d+|%d+|([^|]+)|")
		if line then
			for code,n in line:gmatch("(%d+):(%d+)") do member(tonumber(code),tonumber(n)) end
		end
	end
	local function details()
		local ok,data=pcall(function() return game:GetService("AssetService"):GetBundleDetailsAsync(id) end)
		if ok and data then decode(data.Items) end
	end
	local queried=false
	if #candidates==0 then details() queried=true end
	local index,standard=1,nil
	local function tryOutfits()
		while index<=#candidates do
			local n=candidates[index]
			index=index+1
			local ok,d=pcall(function() return Players:GetHumanoidDescriptionFromOutfitIdAsync(n) end)
			if ok and d then
				if shop.hasBody(d) or shop.hasBody(parts) then
					for _,k in ipairs(shop.bodyKeys) do if parts[k] then d[k]=parts[k] end end
					for _,k in ipairs({"Shirt","Pants","GraphicTShirt","Face","Head","MoodAnimation"}) do
						if (d[k] or 0)==0 and parts[k] then d[k]=parts[k] end
					end
					entry.outfit=n
					if standard then standard:Destroy() end
					return d
				end
				if not standard then standard=d else d:Destroy() end
			end
		end
	end
	local d=tryOutfits()
	if d then return d end
	if not queried then details() end
	if not shop.hasBody(parts) then
		local ok,info=pcall(function()
			return game:GetService("AvatarEditorService"):GetItemDetailsAsync(id,Enum.AvatarItemType.Bundle)
		end)
		if ok and info then decode(info.BundledItems or info.Items) end
	end
	d=tryOutfits()
	if d then return d end
	if standard then
		for _,k in ipairs(shop.bodyKeys) do if parts[k] then standard[k]=parts[k] end end
		return standard
	end
	assert(next(parts),"Không đọc được dữ liệu bộ trang phục.")
	d=Instance.new("HumanoidDescription")
	local accessories={}
	if parts.GraphicTShirt then d.GraphicTShirt=parts.GraphicTShirt end
	for k,n in pairs(parts) do
		local spec=shop.types[k]
		if spec and spec[3] then d[spec[3]]=n
		elseif spec and spec[4] then
			accessories[#accessories+1]={AssetId=n,AccessoryType=Enum.AccessoryType[spec[4]],IsLayered=spec[5]~=nil,Order=spec[5]}
		end
	end
	if #accessories>0 then d:SetAccessories(accessories,true) end
	return d
end
-- Resolve rigid accessories on the generated model only. A Roblox weld
-- includes any authored fitting offsets. When it is absent, pair sockets
-- by name instead of freezing the Handle at its initial world transform.
function shop.restPose(model)
	-- Solve the authored rest frame before measuring or freezing a portrait.
	-- A delayed Motor6D may otherwise leave the head at the asset origin.
	assert(not model.Parent and model~=player.Character)
	local root=model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso")
		or model:FindFirstChild("LowerTorso")
	if not root then return end
	local links={}
	local function link(a,b,ca,cb)
		if not (a and b and ca and cb and a:IsA("BasePart") and b:IsA("BasePart")) then return end
		assert(a:IsDescendantOf(model) and b:IsDescendantOf(model),"Khớp ngoài mẫu")
		links[a]=links[a] or {}
		links[b]=links[b] or {}
		table.insert(links[a],{b,ca*cb:Inverse()})
		table.insert(links[b],{a,cb*ca:Inverse()})
	end
	local children=model:GetDescendants()
	for _,joint in ipairs(children) do
		if joint:IsA("Motor6D") or joint:IsA("Weld") then
			link(joint.Part0,joint.Part1,joint.C0,joint.C1)
		elseif joint:IsA("RigidConstraint") or joint:IsA("AnimationConstraint") then
			local a,b=joint.Attachment0,joint.Attachment1
			if a and b then link(a.Parent,b.Parent,a.CFrame,b.CFrame) end
		end
	end
	-- Prefer motor offsets. Fill gaps with matching rig sockets only.
	for _,j in ipairs(shop.poseChain) do
		local parentPart,child=model:FindFirstChild(j[2]),model:FindFirstChild(j[1])
		if parentPart and child then
			local key=j[3].."RigAttachment"
			local a,b=parentPart:FindFirstChild(key),child:FindFirstChild(key)
			if a and b and a:IsA("Attachment") and b:IsA("Attachment") then
				link(parentPart,child,a.CFrame,b.CFrame)
			end
		end
	end
	local frames={[root]=root.CFrame}
	local queue={root}
	local i=1
	while i<=#queue do
		local base=queue[i]
		i+=1
		for _,edge in ipairs(links[base] or {}) do
			local target=edge[1]
			if not frames[target] then
				frames[target]=frames[base]*edge[2]
				queue[#queue+1]=target
			end
		end
	end
	for _,part in ipairs(children) do
		if part:IsA("BasePart") then
			part.Anchored=true
			part.CanCollide=false
			part.CanTouch=false
			part.CanQuery=false
		end
	end
	for _,part in ipairs(queue) do part.CFrame=frames[part] end
end
function shop.fitAccessories(model)
	local sockets,rigid={},{}
	for _,link in ipairs(model:GetDescendants()) do
		if link:IsA("JointInstance") or link:IsA("WeldConstraint") then
			assert((not link.Part0 or link.Part0:IsDescendantOf(model))
				and (not link.Part1 or link.Part1:IsDescendantOf(model)),"Khớp ngoài mẫu")
		end
	end
	shop.restPose(model)
	for _,part in ipairs(model:GetChildren()) do
		if part.Parent==model and part:IsA("BasePart") then
			for _,a in ipairs(part:GetChildren()) do
				if a:IsA("Attachment") and not a:IsA("Bone") then sockets[a.Name]=a end
			end
		end
	end
	for _,joint in ipairs(model:GetDescendants()) do
		if joint:IsA("RigidConstraint") then
			local a,b=joint.Attachment0,joint.Attachment1
			if a and b and a.Parent and b.Parent then
				if a.Parent.Parent~=model then a,b=b,a end
				if a.Parent.Parent==model and b.Parent.Parent~=model then rigid[b.Parent]=true end
			end
		elseif joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
			local body,h=joint.Part0,joint.Part1
			if body and h then
				if body.Parent~=model then body,h=h,body end
				if body.Parent==model and h.Parent~=model then
					rigid[h]=true
					if joint:IsA("Weld") then
						local delta=body==joint.Part0 and joint.C0*joint.C1:Inverse() or joint.C1*joint.C0:Inverse()
						local enabled=joint.Enabled
						joint.Enabled=false
						h.CFrame=body.CFrame*delta
						joint.Enabled=enabled
					end
				end
			end
		end
	end
	for _,accessory in ipairs(model:GetChildren()) do
		if accessory:IsA("Accessory") then
			local h=accessory:FindFirstChild("Handle")
			if h and h:IsA("BasePart") and h:FindFirstChildOfClass("WrapLayer") then
				-- Keep generated cages and their sockets in both portrait and scene
				-- clones. This model has never been parented to the game.
				model.Archivable=true
				accessory.Archivable=true
				h.Archivable=true
				for _,v in ipairs(h:GetChildren()) do
					if v:IsA("WrapLayer") or v:IsA("Attachment") then v.Archivable=true end
				end
			end
			if h and h:IsA("BasePart") and not rigid[h] then
				-- WrapLayer handles also need the authored socket. The cage alone
				-- cannot move a free handle when the torso changes pose.
				for _,a in ipairs(h:GetChildren()) do
					local mount=sockets[a.Name]
					if mount and a:IsA("Attachment") and not a:IsA("Bone") then
						h.CFrame=mount.Parent.CFrame*mount.CFrame*a.CFrame:Inverse()
						local weld=Instance.new("Weld")
						weld.Name="AccessoryWeld"
						weld.C0,weld.C1=a.CFrame,mount.CFrame
						weld.Part0,weld.Part1=h,mount.Parent
						weld.Parent=h
						break
					end
				end
			end
		end
	end
end
-- A valid R15 model may have default limb IDs, remapped assets or pending
-- textures. Only the physical structure is needed for the private preview.
function shop.buildRig(desc,stale,rigType)
	for attempt=1,2 do
		local model=Players:CreateHumanoidModelFromDescriptionAsync(desc,rigType or Enum.HumanoidRigType.R15)
		assert(not model.Parent and model~=player.Character,"Mẫu phải độc lập với nhân vật đang chơi.")
		if stale() then model:Destroy() return nil end
		local trunk=model:FindFirstChild("UpperTorso") or model:FindFirstChild("LowerTorso") or model:FindFirstChild("Torso")
		if trunk and trunk:IsA("BasePart") and model:FindFirstChildOfClass("Humanoid") then
			local ok,reason=pcall(shop.fitAccessories,model)
			if not ok then model:Destroy() error(reason) end
			return model
		end
		model:Destroy()
	end
	error("Mẫu R15 không có thân hoặc Humanoid.")
end
-- A player entry uses a different key space from marketplace bundle IDs.
local function serverEntry(other)
	return {id="user:"..other.UserId,userId=other.UserId,title=other.DisplayName,username=other.Name}
end
function shop.readColors(character,description)
	-- Some games recolour limbs after applying the description.
	for field,names in pairs({
		HeadColor={"Head"},TorsoColor={"UpperTorso","Torso"},
		LeftArmColor={"LeftUpperArm","Left Arm"},RightArmColor={"RightUpperArm","Right Arm"},
		LeftLegColor={"LeftUpperLeg","Left Leg"},RightLegColor={"RightUpperLeg","Right Leg"}
	}) do
		local part=character:FindFirstChild(names[1]) or (names[2] and character:FindFirstChild(names[2]))
		if part and part:IsA("BasePart") and part.Color then description[field]=part.Color end
	end
end
local function getLook(entry)
	if entry.snapshot then return entry.snapshot:Clone() end
	if entry.account then return Players:GetHumanoidDescriptionFromUserIdAsync(entry.account) end
	if not entry.userId then
		if entry.directOutfit then return Players:GetHumanoidDescriptionFromOutfitIdAsync(entry.outfit) end
		return shop.readBody(entry)
	end
	local other=Players:GetPlayerByUserId(entry.userId)
	assert(other and other~=player,"Người chơi đã rời máy chủ.")
	local character=other.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	assert(humanoid,"Nhân vật chưa tải xong. Hãy chọn lại sau khi hồi sinh.")
	local description=humanoid:GetAppliedDescription()
	assert(description,"Game không cung cấp ngoại hình hiện tại.")
	shop.readColors(character,description)
	return description
end
-- Compose from an immutable base. Removing an item restores the underlying outfit.
local classic={
	Shirt={"Shirt","ShirtTemplate"}, Pants={"Pants","PantsTemplate"},
	TShirt={"ShirtGraphic","Graphic"}
}
local function shoeIds(entry)
	if entry.pair then return entry.pair end
	local pair={}
	local function decode(items)
		for _,v in ipairs(items or {}) do
			local kind=shop.assetType(v.AssetType or v.assetType or v.AssetTypeId)
			if kind=="LeftShoeAccessory" or kind=="70" then pair.LeftShoe=v.Id or v.id end
			if kind=="RightShoeAccessory" or kind=="71" then pair.RightShoe=v.Id or v.id end
		end
	end
	decode(entry.bundled)
	if not (pair.LeftShoe and pair.RightShoe) then
		decode(game:GetService("AssetService"):GetBundleDetailsAsync(entry.bundleId).Items)
	end
	assert(pair.LeftShoe and pair.RightShoe,"Không tìm thấy đủ hai chiếc giày.")
	entry.pair=pair
	return pair
end
-- Only import the requested fields. A head or a movement pack must never
-- replace clothes, body proportions or the rest of the current outfit.
function shop.bundleFields(entry)
	if entry.fields then return entry.fields end
	local fields={}
	local facial={}
	local head=entry.kind=="HeadPack"
	local function read(items)
		for _,item in ipairs(items or {}) do
			local key=shop.assetType(item.AssetType or item.assetType or item.AssetTypeId)
			local id=tonumber(item.Id or item.id)
			if key=="DynamicHead" then key="Head" end
			if key and id and id>0 then
				if head then
					if key=="Head" or key=="MoodAnimation" then fields[key]=id end
					if key=="EyebrowAccessory" or key=="EyelashAccessory" then facial[key]=id end
				else
					for _,s in ipairs(shop.states) do
						if key==s[1].."Animation" then fields[key]=id end
					end
				end
			end
		end
	end
	read(entry.bundled)
	if (head and not fields.Head) or not next(fields) then
		local bundle=game:GetService("AssetService"):GetBundleDetailsAsync(entry.bundleId)
		read(bundle.Items)
		for _,item in ipairs(bundle.Items or {}) do
			if item.Type=="UserOutfit" then
				local d=Players:GetHumanoidDescriptionFromOutfitIdAsync(item.Id)
				if head then
					if d.Head and d.Head>0 then fields.Head=d.Head fields.MoodAnimation=d.MoodAnimation end
				else
					for _,s in ipairs(shop.states) do
						local key=s[1].."Animation"
						if d[key] and d[key]>0 then fields[key]=d[key] end
					end
				end
				d:Destroy()
				break
			end
		end
	end
	assert(next(fields) and (not head or fields.Head),"Gói chưa có dữ liệu để mặc thử.")
	entry.fields=fields
	entry.facial=facial
	return fields
end
function shop.applyMakeup(desc,entry)
	local key=shop.types[entry.kind][1]
	local kind=Enum.MakeupType[key]
	for _,obj in ipairs(desc:GetChildren()) do
		if obj:IsA("MakeupDescription") and obj.MakeupType==kind then obj:Destroy() end
	end
	local makeup=Instance.new("MakeupDescription")
	makeup.AssetId=entry.assetId
	makeup.MakeupType=kind
	makeup.Order=({Face=1,Lip=2,Eye=3})[key]
	makeup.Parent=desc
end

local function assemble(desc,items)
	for _,e in ipairs(items) do
		if e.kind=="Animations" or e.kind=="HeadPack" then
			if e.kind=="HeadPack" then desc.MoodAnimation=0 end
			for k,v in pairs(shop.bundleFields(e)) do desc[k]=v end
		end
	end
	local replace,add={},{}
	local facial={}
	for _,entry in ipairs(items) do
		local t=shop.types[entry.kind]
		if entry.kind=="Animations" or entry.kind=="HeadPack" then
			if entry.kind=="HeadPack" then facial=entry.facial or {} end
			-- Bundles go on first, so a specific walk overrides a pack in either order.
		elseif entry.kind=="EmoteAnimation" then
			desc:SetEmotes({BhubPreview={entry.assetId}})
			desc:SetEquippedEmotes({"BhubPreview"})
		elseif entry.kind:match("Makeup$") then
			shop.applyMakeup(desc,entry)
		elseif t[3] then
			desc[t[3]]=entry.assetId
		elseif entry.kind=="Shoes" then
			for name,id in pairs(shoeIds(entry)) do
				replace[name]=true
				add[#add+1]={AssetId=id,AccessoryType=Enum.AccessoryType[name],IsLayered=true,Order=7}
			end
		else
			for _,other in pairs(shop.types) do
				if other[1]==t[1] and other[4] then replace[other[4]]=true end
			end
			local asset={AssetId=entry.assetId,AccessoryType=Enum.AccessoryType[t[4]],IsLayered=t[5]~=nil}
			if t[5] then asset.Order=t[5] end
			add[#add+1]=asset
		end
	end
	for key,id in pairs(facial) do
		local name=shop.types[key][4]
		if not replace[name] then
			replace[name]=true
			add[#add+1]={AssetId=id,AccessoryType=Enum.AccessoryType[name],IsLayered=true,Order=8}
		end
	end
	if #add>0 then
		local keep={}
		for _,a in ipairs(desc:GetAccessories(true)) do
			local name=tostring(a.AccessoryType):match("([%w]+)$")
			if not replace[name] then
				local clean=table.clone(a)
				if not clean.IsLayered then clean.Order=nil clean.Puffiness=nil end
				keep[#keep+1]=clean
			end
		end
		for _,a in ipairs(add) do keep[#keep+1]=a end
		table.sort(keep,function(a,b)
			if a.Order==b.Order then return a.AssetId<b.AssetId end
			return (a.Order or 0)<(b.Order or 0)
		end)
		local n=0
		for _,a in ipairs(keep) do
			if a.IsLayered then n=n+1 a.Order=n end
		end
		desc:SetAccessories(keep,true)
	end
	return desc
end
function shop.headMounts(char,visit)
	local head=char:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return end
	for _,acc in ipairs(char:GetChildren()) do
		if not acc:IsA("Accessory") then continue end
		local h=acc:FindFirstChild("Handle")
		if not h or not h:IsA("BasePart") or h:FindFirstChildOfClass("WrapLayer") then continue end
		local weld=h:FindFirstChild("AccessoryWeld")
		if not weld or not weld:IsA("Weld") then continue end
		local front=weld.Part0==head and weld.Part1==h
		if not front and not (weld.Part0==h and weld.Part1==head) then continue end
		local mesh=h:IsA("MeshPart") and h or h:FindFirstChildOfClass("SpecialMesh")
		if not mesh or not mesh.MeshId or mesh.MeshId=="" then continue end
		local key=acc.Name.."|"..mesh.MeshId
		visit(key,head,h,weld,front)
	end
end
function shop.meshKey(part,model)
	if not part:IsA("MeshPart") or not part.MeshId or part.MeshId=="" then return end
	local parent=part.Parent
	if parent==model and part.Name~="HumanoidRootPart" then return part.Name.."|"..part.MeshId end
	if parent and parent:IsA("Accessory") and parent.Parent==model then
		return "Accessory|"..parent.Name.."|"..part.MeshId
	end
end
function shop.captureStyle(char,original)
	local hum=char:FindFirstChildOfClass("Humanoid")
	local style={fabric=shop.readFabric(char,original),fittings={},rigType=hum and hum.RigType}
	-- A game's current mesh finish can differ from the account description.
	style.meshes={}
	for _,part in ipairs(char:GetDescendants()) do
		local key=shop.meshKey(part,char)
		if key then
			local surface=part:FindFirstChildOfClass("SurfaceAppearance")
			if surface then
				surface=surface:Clone()
				if surface then surface:ClearAllChildren() end
			end
			if style.meshes[key]~=nil then style.meshes[key]=false
			else style.meshes[key]={texture=part.TextureID,color=part.Color,material=part.Material,
				reflectance=part.Reflectance,surface=surface} end
		end
	end
	shop.headMounts(char,function(key,head,h,weld,front)
		local delta=front and weld.C0*weld.C1:Inverse() or weld.C1*weld.C0:Inverse()
		-- Ambiguous duplicates or implausibly remote handles use the outfit's own sockets.
		if style.fittings[key]~=nil or delta.Position.Magnitude>2*head.Size.Magnitude then
			style.fittings[key]=false
		else
			style.fittings[key]={offset=delta,head=head.Size,handle=h.Size}
		end
	end)
	return style
end
function shop.readFabric(char,original)
	local result={}
	for kind,spec in pairs(classic) do
		local item=char:FindFirstChildOfClass(spec[1])
		local url=item and item[spec[2]]
		if original and preview and preview.native then
			for _,record in ipairs(preview.clothing or {}) do
				if record.obj==item and record.key==spec[2] then url=record.old end
			end
		end
		if url and url~="" then result[kind]=url end
	end
	return result
end
function shop.selfDescription(char)
	local h=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",4)
	assert(h,"Chờ nhân vật tải xong.")
	local ok,d=pcall(function() return h:GetAppliedDescription() end)
	local fromAccount=false
	if not ok or not d then
		d=Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
		fromAccount=true
	elseif not shop.hasBody(d) and d.Head==0 and d.Face==0 and d.Shirt==0 and d.Pants==0
		and d.GraphicTShirt==0 and #d:GetAccessories(true)==0 then
		local success,profile=pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId) end)
		if success and profile then
			d:Destroy()
			d=profile
			fromAccount=true
		end
	end
	if not fromAccount then shop.readColors(char,d) end
	return d,h.RigType,fromAccount
end
function shop.applyStyle(model,source,items)
	if source and source.meshes then
		for _,part in ipairs(model:GetDescendants()) do
			local key=shop.meshKey(part,model)
			local data=key and source.meshes[key]
			if data then
				pcall(function()
					if data.texture and data.texture~="" then part.TextureID=data.texture end
					if data.color then part.Color=data.color end
					if data.material then part.Material=data.material end
					if data.reflectance then part.Reflectance=data.reflectance end
					if data.surface then
						local skin=data.surface:Clone()
						if skin then
							local old=part:FindFirstChildOfClass("SurfaceAppearance")
							if old then old:Destroy() end
							skin.Parent=part
						end
					end
				end)
			end
		end
	end
	if source and source.fittings and next(source.fittings) then
		local sameHead=true
		for _,item in ipairs(items) do
			if item.kind=="Head" or item.kind=="HeadPack" or item.kind=="DynamicHead" then sameHead=false break end
		end
		if sameHead then
			shop.headMounts(model,function(key,head,h,weld,front)
				local fit=source.fittings[key]
				if not fit or (head.Size-fit.head).Magnitude>.015 or (h.Size-fit.handle).Magnitude>.015 then return end
				local enabled=weld.Enabled
				weld.Enabled=false
				if front then weld.C0=fit.offset*weld.C1 else weld.C1=fit.offset*weld.C0 end
				h.CFrame=head.CFrame*fit.offset
				weld.Enabled=enabled
			end)
		end
	end
	-- Mirror only texture values on the private rig. Explicit edits win.
	if source and source.fabric then
		for kind,url in pairs(source.fabric) do
			local overridden=false
			for _,item in ipairs(items) do
				if item.kind==kind then overridden=true break end
			end
			if not overridden then
				local spec=classic[kind]
				local garment=model:FindFirstChildOfClass(spec[1]) or Instance.new(spec[1])
				garment[spec[2]]=url
				garment.Parent=model
			end
		end
	end
end
-- Keep the source rig unless a newly added item requires an R15 body.
function shop.lookRig(source,items)
	if not source or source.rigType~=Enum.HumanoidRigType.R6 then return nil end
	for _,item in ipairs(items) do
		local spec=shop.types[item.kind]
		if (spec and spec[5]) or item.kind=="Shoes" or item.kind=="DynamicHead" or item.kind=="HeadPack"
			or item.kind=="Animations" or item.kind:match("Animation$") then return nil end
	end
	return Enum.HumanoidRigType.R6
end
local function buildLook(p,entry)
	local items={}
	if entry.baseSlot then
		if preview then
			p.source=preview.source
			if p.source and p.source.fabric then
				p.source=table.clone(p.source)
				p.source.fabric=table.clone(p.source.fabric)
				p.source.fabric[entry.kind]=nil
			end
		end
		local humanoid=assert(p.char:FindFirstChildOfClass("Humanoid"))
		p.base=preview and preview.base:Clone() or humanoid:GetAppliedDescription()
		items=preview and table.clone(preview.items) or {}
		if entry.baseSlot=="accessory" then
			local keep={}
			for _,a in ipairs(p.base:GetAccessories(true)) do
				if a.AssetId~=entry.assetId then keep[#keep+1]=a end
			end
			p.base:SetAccessories(keep,true)
		else
			p.base[entry.baseSlot]=0
		end
		p.entry={id="base",title="Gốc"}
	elseif entry.saved then
		p.base=entry.base:Clone()
		p.original=entry.original
		p.fromAccount=entry.fromAccount
		p.source=entry.source
		items=table.clone(entry.items)
	elseif entry.mix then
		local desc,_,fromAccount=shop.selfDescription(p.char)
		if shop.applied then desc:Destroy() desc=shop.applied.base:Clone() end
		p.base,p.fromAccount=desc,fromAccount
		p.source=shop.captureStyle(p.char,true)
		p.original=true
		items=table.clone(entry.items)
	elseif entry.kind then
		if preview then
			p.base=preview.base:Clone()
			p.original=preview.original
			p.fromAccount=preview.fromAccount
			p.source=preview.source
		else
			local desc,_,fromAccount=shop.selfDescription(p.char)
			p.base=desc
			p.fromAccount=fromAccount
			p.source=shop.captureStyle(p.char,true)
			p.original=true
		end
		local remove=false
		local slot=shop.types[entry.kind][1]
		for _,old in ipairs(preview and preview.items or {}) do
			if old.id==entry.id then remove=shop.active(entry,preview)
			elseif shop.types[old.kind][1]~=slot
				and not (slot=="shoes" and (old.kind=="LeftShoeAccessory" or old.kind=="RightShoeAccessory"))
				and not (old.kind=="Shoes" and (slot=="leftshoe" or slot=="rightshoe")) then
				items[#items+1]=old
			end
		end
		if not remove then items[#items+1]=entry end
		if remove and #items==0 and p.original then return nil end
		if remove then p.entry=items[#items] or p.source or {id="base",title="Gốc"} end
	else
		p.base=getLook(entry)
		if entry.userId and not entry.snapshot then
			local other=Players:GetPlayerByUserId(entry.userId)
			local live=other and other.Character
			if live then
				local style=shop.captureStyle(live)
				entry.fabric,entry.fittings,entry.rigType=style.fabric,style.fittings,style.rigType
				entry.meshes=style.meshes
				entry.wheel=nil
				pcall(function()
					local hum=live:FindFirstChildOfClass("Humanoid")
					local d=hum:FindFirstChildOfClass("HumanoidDescription") or p.base
					local slots=d:GetEquippedEmotes()
					if #slots>0 then entry.wheel={list=d:GetEmotes(),equipped=slots} end
				end)
			end
		end
		p.source=entry.fabric and table.clone(entry) or entry
	end
	p.items=items
	p.native=p.original and not p.fromAccount and #items>0
	-- Only texture templates may be applied directly to the live character.
	for _,v in ipairs(items) do
		if not classic[v.kind] and v.kind~="Face" then p.native=false break end
	end
	if p.native then
		local hum=p.char:FindFirstChildOfClass("Humanoid")
		p.rigType=hum and hum.RigType
	else
		p.rigType=shop.lookRig(p.source,items)
	end
	p.working=p.base:Clone()
	local desc=assemble(p.working,items)
	shop.motionFields(p,desc)
	return desc
end
-- Classic clothing uses Roblox's own character renderer and lighting on the live avatar.
-- Read the template from a temporary unparented model, then keep only the texture URLs.
local function collectClassic(p)
	p.templates={}
	for _,e in ipairs(p.items) do
		if e.kind=="Face" then
			local function decal(model)
				local head=model:FindFirstChild("Head")
				if not head or head:FindFirstChildOfClass("FaceControls") then return end
				local face=head:FindFirstChildOfClass("Decal")
				if face and face.Name:lower()=="face" then return face end
			end
			local src,dst=decal(p.model),decal(p.char)
			if not src or not dst or src.Texture=="" or src.Face~=dst.Face then return false end
			table.insert(p.templates,{target=dst,key="Texture",url=src.Texture})
			continue
		end
		local t=classic[e.kind]
		if not t then return false end
		local part=p.model:FindFirstChildOfClass(t[1])
		if not part or not part[t[2]] or part[t[2]]=="" then return false end
		p.templates[#p.templates+1]={class=t[1],key=t[2],url=part[t[2]]}
	end
	return true
end
local function dressClassic(p)
	p.clothing={}
	for _,v in ipairs(p.templates) do
		local obj=v.target or p.char:FindFirstChildOfClass(v.class)
		local created=not obj
		if not obj then obj=Instance.new(v.class) end
		p.clothing[#p.clothing+1]={obj=obj,owner=obj.Parent or p.char,key=v.key,old=obj[v.key],url=v.url,created=created}
		obj[v.key]=v.url
		if created then obj.Parent=p.char end
	end
	p.rig="Classic"
end

-- Use the live rig for matching bodies, accessories and layered clothing.
-- Preserve the game rig, joint hierarchy and body dimensions during local mesh changes.
function shop.releaseFit(p)
	if not p.fit then return end
	for i=#p.fit,1,-1 do
		local change=p.fit[i]
		pcall(function()
			if change.backup then
				local body=change.object
				if not change.committed or body.MeshId==change.meshId then
					body:ApplyMesh(change.backup)
					if body.Size~=change.size then body.Size=change.size end
				end
			elseif not change.field then
				change.object:Destroy()
			elseif change.object[change.field]==change.value then
				change.object[change.field]=change.before
			end
		end)
		if change.backup then change.backup:Destroy() end
	end
	p.fit=nil
end

function shop.fitOnCharacter(p)
	local char,model=p.char,p.model
	local hum=char:FindFirstChildOfClass("Humanoid")
	local donor=model:FindFirstChildOfClass("Humanoid")
	if not hum or not donor or hum.RigType~=donor.RigType or not hum.AddAccessory then return false end
	local pairsOfParts={}
	local bodyMeshes={}
	local accessories={}
	for _,part in ipairs(model:GetChildren()) do
		if part:IsA("Accessory") then
			table.insert(accessories,part)
		elseif part:IsA("CharacterMesh") then table.insert(bodyMeshes,part)
		elseif part:IsA("BasePart") and part.Name~="HumanoidRootPart" then
			local live=char:FindFirstChild(part.Name)
			if not live or live.ClassName~=part.ClassName then return false end
			if not part:IsA("MeshPart") and (live.Size-part.Size).Magnitude>.025 then return false end
			table.insert(pairsOfParts,{live,part})
		end
	end
	if #pairsOfParts<6 then return false end
	p.fit={}
	local function keep(object)
		table.insert(p.fit,{object=object})
		return object
	end
	local function set(object,field,value)
		if object[field]==value then return end
		table.insert(p.fit,{object=object,field=field,before=object[field],value=value})
		object[field]=value
	end
	for _,piece in ipairs(char:GetChildren()) do
		if piece:IsA("CharacterMesh") then
			set(piece,"Parent",nil)
		elseif piece:IsA("Accessory") then
			for _,part in ipairs(piece:GetDescendants()) do
				if part:IsA("WrapLayer") then set(part,"Enabled",false) end
				if part:IsA("BasePart") or part:IsA("Decal") then set(part,"Transparency",1) end
			end
		end
	end
	for _,src in ipairs(bodyMeshes) do
		local copy=keep(assert(src:Clone()))
		copy:ClearAllChildren()
		copy.Parent=char
	end
	for _,pair in ipairs(pairsOfParts) do
		local body,source=pair[1],pair[2]
		if body:IsA("MeshPart") then
			if body.MeshId~=source.MeshId then
				local backup=assert(body:Clone(),"Body part unavailable")
				backup:ClearAllChildren()
				local change={object=body,backup=backup,size=body.Size,meshId=source.MeshId}
				table.insert(p.fit,change)
				body:ApplyMesh(source)
				if body.Size~=change.size then body.Size=change.size end
				assert(body.MeshId==source.MeshId,"Mesh rejected")
				change.committed=true
				p.meshCount=(p.meshCount or 0)+1
			end
			local old=body:FindFirstChildOfClass("SurfaceAppearance")
			local surface=source:FindFirstChildOfClass("SurfaceAppearance")
			if old then set(old,"Parent",nil) end
			if surface then
				local skin=keep(assert(surface:Clone()))
				skin:ClearAllChildren()
				skin.Parent=body
			end
		end
		for _,key in ipairs({"Color","Material","Reflectance"}) do set(body,key,source[key]) end
		if body:IsA("MeshPart") then set(body,"TextureID",source.TextureID) end
		local mesh=body:FindFirstChildOfClass("SpecialMesh")
		local other=source:FindFirstChildOfClass("SpecialMesh")
		if mesh then set(mesh,"Parent",nil) end
		if other then
			local copy=keep(assert(other:Clone()))
			copy:ClearAllChildren()
			copy.Parent=body
		end
		if body.Name=="Head" then
			local face=body:FindFirstChildOfClass("Decal")
			local target=source:FindFirstChildOfClass("Decal")
			if target and not face then
				face=keep(Instance.new("Decal"))
				face.Name="face"
				face.Parent=body
			end
			if face then
				if target then set(face,"Texture",target.Texture) end
				set(face,"Transparency",target and target.Transparency or 1)
			end
		end
	end
	for _,spec in pairs(classic) do
		local live=char:FindFirstChildOfClass(spec[1])
		local source=model:FindFirstChildOfClass(spec[1])
		if source and not live then
			live=keep(Instance.new(spec[1]))
			live.Parent=char
		end
		if live then set(live,spec[2],source and source[spec[2]] or "") end
	end
	-- Only weld an unconnected, massless handle to a body part. Never reposition a live limb.
	local function mount(source)
		local item=keep(assert(source:Clone()))
		local handle=item:FindFirstChild("Handle")
		assert(handle and handle:IsA("BasePart"),"Missing handle")
		for _,v in ipairs(item:GetDescendants()) do
			if v:IsA("BasePart") and v~=handle then error("Multipart accessory") end
			if v:IsA("JointInstance") or v:IsA("Constraint") or v:IsA("WeldConstraint") or v:IsA("BodyMover")
				or v:IsA("LuaSourceContainer") or v:IsA("Sound") or v:IsA("ProximityPrompt") or v:IsA("ClickDetector") then
				v:Destroy()
			end
		end
		handle.CanCollide=false
		handle.CanTouch=false
		handle.CanQuery=false
		handle.Massless=true
		handle.Anchored=false
		local from=source:FindFirstChild("Handle")
		local authored=from:FindFirstChild("AccessoryWeld")
		local target,c0,c1
		if authored and authored:IsA("Weld") then
			local first=authored.Part0==from
			local anchor=first and authored.Part1 or authored.Part0
			if (first or authored.Part1==from) and anchor and anchor.Parent==model then
				local part=char:FindFirstChild(anchor.Name)
				if part and part:IsA("BasePart") and part.Parent==char and part.Name~="HumanoidRootPart" then
					target=part
					c0=first and authored.C1 or authored.C0
					c1=first and authored.C0 or authored.C1
				end
			end
		end
		if not target then
			for _,pin in ipairs(handle:GetChildren()) do
				if pin.ClassName=="Attachment" then
					for _,pair in ipairs(pairsOfParts) do
						local point=pair[1]:FindFirstChild(pin.Name)
						if point and point:IsA("Attachment") and point.CFrame and pin.CFrame then
							target,c0,c1=pair[1],point.CFrame,pin.CFrame
							break
						end
					end
					if target then break end
				end
			end
		end
		if target then
			handle.CFrame=target.CFrame*c0*c1:Inverse()
			local link=Instance.new("Weld")
			link.Name="AccessoryWeld"
			link.C0,link.C1=c0,c1
			link.Part0,link.Part1=target,handle
			link.Parent=handle
			item.Parent=char
		else
			hum:AddAccessory(item)
			local weld=handle:FindFirstChild("AccessoryWeld")
			local body=weld and (weld.Part0==handle and weld.Part1 or weld.Part1==handle and weld.Part0)
			assert(body and body.Parent==char and item.Parent==char,"Missing socket")
		end
	end
	p.skipped=0
	for _,source in ipairs(accessories) do
		local start=#p.fit
		local ok=pcall(mount,source)
		if not ok then
			while #p.fit>start do table.remove(p.fit).object:Destroy() end
			p.skipped=p.skipped+1
		end
	end
	return true
end

local function roster(reset,leaving)
	if closing or tab~="server" then return end
	local word=string.lower(input.Text:gsub("^@",""))
	local list={}
	for _,other in ipairs(Players:GetPlayers()) do
		if other~=player and other~=leaving and (string.find(string.lower(other.Name),word,1,true)
			or string.find(string.lower(other.DisplayName),word,1,true)) then
			list[#list+1]=serverEntry(other)
		end
	end
	table.sort(list,function(a,b) return a.username:lower()<b.username:lower() end)
	glass.say(empty,word=="" and "Chưa có người chơi khác trong máy chủ." or "Không tìm thấy người chơi.")
	local keep=false
	for _,entry in ipairs(list) do
		if selected.id==entry.id then selected=entry keep=true break end
	end
	if #list>0 and not keep then selected=list[1] end
	render(list,reset)
	if #list>0 then status(#list.." người chơi  ·  Chọn người rồi bấm Sao chép.")
	else status("Không có người chơi phù hợp.") end
end
local joined=Players.PlayerAdded:Connect(function() roster(false) end)
local left=Players.PlayerRemoving:Connect(function(other) roster(false,other) end)

-- Solve the preview skeleton from attachment positions and observed body rotations.
-- No Motor6D, humanoid state or animation tracks are required on the local character.
local skeleton={
	{"LowerTorso","HumanoidRootPart","Root","Torso"},
	{"UpperTorso","LowerTorso","Waist","Torso"},
	{"Head","UpperTorso","Neck","Head"}
}
for _,side in ipairs({"Left","Right"}) do
	for _,joint in ipairs({
		{"UpperArm","UpperTorso","Shoulder"," Arm"},{"LowerArm",side.."UpperArm","Elbow"," Arm"},
		{"Hand",side.."LowerArm","Wrist"," Arm"},{"UpperLeg","LowerTorso","Hip"," Leg"},
		{"LowerLeg",side.."UpperLeg","Knee"," Leg"},{"Foot",side.."LowerLeg","Ankle"," Leg"}
	}) do
		skeleton[#skeleton+1]={side..joint[1],joint[2],side..joint[3],side..joint[4]}
	end
end
shop.poseChain=skeleton
shop.r6Chain={
	{"Torso","HumanoidRootPart","Root","LowerTorso"},{"Head","Torso","Neck","Head"},
	{"Left Arm","Torso","LeftShoulder","LeftUpperArm"},{"Right Arm","Torso","RightShoulder","RightUpperArm"},
	{"Left Leg","Torso","LeftHip","LeftUpperLeg"},{"Right Leg","Torso","RightHip","RightUpperLeg"}
}
local function rootOf(m)
	if not m then return nil end
	for _,key in ipairs({"HumanoidRootPart","LowerTorso","Torso","UpperTorso"}) do
		local part=m:FindFirstChild(key)
		if part and part:IsA("BasePart") then return part end
	end
	return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)
end
-- The pose driver and fitting-room rigs stay in their own WorldModels.
function shop.inStudio(p)
	return not p.detached and p.model.Parent==p.world and p.world.Parent==p.view
		and p.view:IsDescendantOf(parent) and not p.view:IsDescendantOf(workspace)
end
function shop.mount(p,view,name)
	assert(view:IsA("ViewportFrame") and view:IsDescendantOf(parent) and not view:IsDescendantOf(workspace))
	assert(not p.model.Parent and p.model~=player.Character)
	p.view=view
	p.world=ui("WorldModel",view,{Name=name})
	p.model.Parent=p.world
	assert(shop.inStudio(p))
	table.insert(p.connections,p.model.DescendantRemoving:Connect(function(v)
		if v:IsA("BasePart") then p.detached=true end
	end))
end
-- Static miniatures have their own camera and WorldModel. One worker services
-- visible saved cards only. The live avatar reuses the just-built rig.
do
	local current={view=shop.selfView,angle=0,generation=0}
	local turn
	shop.portraitEvents={}
	local function listen(event,callback)
		table.insert(shop.portraitEvents,event:Connect(callback))
	end
	local jobs,running={},false
	local function release(slot)
		if slot.world then slot.world:Destroy() slot.world=nil end
		slot.view.Visible=false
		slot.box=nil
	end
	local function frame(slot,aspect)
		if not slot.box then return end
		local bounds,ext=slot.box[1],slot.box[2]
		local angle=slot.angle or .08
		local width=ext.X*math.abs(math.cos(angle))+ext.Z*math.abs(math.sin(angle))
		local radius=math.max(ext.Y*.5,width*.5/aspect,.1)
		local distance=radius*1.025/math.tan(math.rad(13))+ext.Z*.42
		local pos=bounds.Position
		slot.camera.CFrame=CFrame.lookAt(pos+Vector3.new(math.sin(angle),.016,-math.cos(angle))*distance,pos)
	end
	function shop.framePortrait()
		local size=current.view.AbsoluteSize
		local aspect=size and size.Y>0 and size.X/size.Y or (shop.tall and .98 or 1.22)
		frame(current,math.max(.4,aspect))
	end
	listen(current.view:GetPropertyChangedSignal("AbsoluteSize"),shop.framePortrait)
	listen(current.view.InputBegan,function(ev)
		if turn or (ev.UserInputType~=touch and ev.UserInputType~=mouse) then return end
		turn={event=ev,x=ev.Position.X,angle=current.angle}
	end)
	listen(inputService.InputChanged,function(ev)
		if not turn or (ev~=turn.event and not (turn.event.UserInputType==mouse and ev.UserInputType==Enum.UserInputType.MouseMovement)) then return end
		current.angle=turn.angle+(ev.Position.X-turn.x)*math.pi/math.max(60,current.view.AbsoluteSize.X)
		shop.framePortrait()
	end)
	listen(inputService.InputEnded,function(ev)
		if turn and (ev==turn.event or (turn.event.UserInputType==mouse and ev.UserInputType==mouse)) then turn=nil end
	end)
	listen(inputService.WindowFocusReleased,function() turn=nil end)
	local function mount(slot,rig)
		assert(not rig.Parent and rig~=player.Character and rig:FindFirstChild("Head"),"Incomplete portrait")
		for _,part in ipairs(rig:GetDescendants()) do
			if part:IsA("BaseScript") or part:IsA("BodyMover") then part:Destroy()
			elseif part:IsA("BasePart") then
				part.CanCollide=false
				part.CanTouch=false
				part.CanQuery=false
				part.Anchored=true
				part.LocalTransparencyModifier=0
			end
		end
		local actor=assert(rig:FindFirstChildOfClass("Humanoid"))
		actor.EvaluateStateMachine=false
		actor.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
		actor.AutomaticScalingEnabled=false
		shop.restPose(rig)
		rig:PivotTo(CFrame.new())
		local cf,sz=rig:GetBoundingBox()
		assert(sz.Y>0)
		if not slot.camera then
			slot.camera=ui("Camera",slot.view,{Name="PortraitCamera",FieldOfView=26})
			slot.view.CurrentCamera=slot.camera
		end
		release(slot)
		slot.world=ui("WorldModel",slot.view,{Name="PortraitWorld"})
		rig.Parent=slot.world
		slot.box={cf,sz}
		if slot==current then shop.framePortrait() else frame(slot,1.08) end
		slot.view.Visible=true
		if slot==current then shop.selfState.Visible=false
		elseif slot.label then slot.label.Visible=false end
	end
	local function drain()
		if closing then return end
		local slot,e=next(jobs)
		if jobs[current] then slot,e=current,jobs[current] end
		if not slot then running=false return end
		jobs[slot]=nil
		local generation=slot.generation
		local function stale()
			return closing or not panel.Visible or slot.target~=e or slot.generation~=generation or (slot~=current and not wardrobe.Visible)
		end
		local d,rig,rigType
		if not stale() then
			local ok,reason=pcall(function()
				if slot==current then
					if e==preview and e.resolved then d,rigType=e.resolved:Clone(),e.rigType
					elseif e==player.Character then d,rigType=shop.selfDescription(e) end
				else
					d=e.base:Clone()
					rigType=shop.lookRig(e.source,e.items)
					assemble(d,e.items)
				end
				if stale() then return end
				assert(d,"Không có dữ liệu nhân vật")
				rig=shop.buildRig(d,stale,rigType)
				if rig and not stale() then
					if e==player.Character then shop.applyStyle(rig,shop.captureStyle(e), {})
					else shop.applyStyle(rig,e.source,e.items) end
					mount(slot,rig)
					rig=nil
				end
			end)
			if rig then rig:Destroy() end
			if d then d:Destroy() end
			if not ok and not stale() then
				if slot.label then
					slot.label.Visible=true
					glass.say(slot.label,glass.english and "Preview unavailable" or "Chưa tải được mẫu")
				else
					release(current)
					shop.selfState.Visible=true
					glass.say(shop.selfState,"Chạm để tải lại")
					warn("Avatar Studio · CurrentLook: "..tostring(reason))
					if current.attempt<2 then
						task.delay(.35*(current.attempt+1),function()
							if not stale() then shop.updatePortrait(true,current.attempt+1) end
						end)
					end
				end
			end
		end
		if next(jobs) and not closing then task.delay(glass.light and .22 or .09,drain) else running=false end
	end
	local function schedule(slot,e)
		jobs[slot]=e
		if not running then running=true task.delay(.09,drain) end
	end
	function shop.preparePortrait(p)
		-- Clone the pristine local model, before any live pose offsets are applied.
		pcall(function()
			if p.model.Archivable~=false and p.model.Clone then p.portrait=p.model:Clone() end
		end)
	end
	function shop.updatePortrait(force,attempt)
		local key=preview or player.Character
		if not force and current.target==key then return end
		current.attempt=attempt or 0
		current.generation+=1
		turn=nil
		current.target=key
		jobs[current]=nil
		release(current)
		shop.selfState.Visible=true
		glass.say(shop.selfState,"Đang dựng mẫu 3D…")
		if not key or closing or not panel.Visible then current.target=nil return end
		if preview and preview.portrait then
			local model=preview.portrait
			preview.portrait=nil
			if pcall(mount,current,model) then return end
			model:Destroy()
		end
		schedule(current,key)
	end
	listen(shop.selfState.Activated,function() shop.updatePortrait(true) end)
	if player.CharacterAppearanceLoaded then
		listen(player.CharacterAppearanceLoaded,function(char)
			if char==player.Character and not closing then
				shop.syncWheel()
				if not preview then shop.updatePortrait(true) end
			end
		end)
	end
	-- Match miniature slots by look across virtualized row changes. Reparent
	-- overlapping cards so scrolling one row only queues the newly exposed row.
	function shop.reusePortraits(offset)
		local active,free={},{}
		for _,c in ipairs(cards) do
			if c.slot then
				if c.slot.target then active[c.slot.target]=c.slot else free[#free+1]=c.slot end
				c.slot=nil
			end
		end
		local function bindSlot(c,slot)
			c.slot=slot
			if slot.view.Parent~=c.button then
				slot.view.Parent=c.button
				slot.label.Parent=c.button
			end
		end
		for i,c in ipairs(cards) do
			local e=visible[offset+i]
			if e and active[e] then bindSlot(c,active[e]) active[e]=nil end
		end
		for _,slot in pairs(active) do free[#free+1]=slot end
		for i,c in ipairs(cards) do
			local e=visible[offset+i]
			if not c.slot and e and e.saved and #free>0 then bindSlot(c,table.remove(free)) end
		end
		for _,c in ipairs(cards) do
			if not c.slot and #free>0 then bindSlot(c,table.remove(free)) end
		end
	end
	function shop.cardPortrait(c,e)
		local slot=c.slot
		if e and e.saved and panel.Visible and wardrobe.Visible then
			if not slot then
				slot={view=ui("ViewportFrame",c.button,{Name="SavedLook",BackgroundTransparency=1,
					Active=false,Interactable=false,Selectable=false,Visible=false,
					BorderSizePixel=0,Ambient=rgb(179,182,194),LightColor=rgb(255,248,241),LightDirection=Vector3.new(-.45,-.58,.78)})}
				slot.label=text(c.button,"Waiting3D",0,0,1,1,"Đang dựng",11,muted)
				slot.label.TextXAlignment=Enum.TextXAlignment.Center
				c.slot=slot
			end
			place(slot.view,3,1,cardW-6,rowH-35)
			place(slot.label,3,1,cardW-6,rowH-35)
			if slot.target~=e then
				slot.generation=(slot.generation or 0)+1
				release(slot)
				slot.target=e
				slot.label.Visible=true
				glass.say(slot.label,"Đang dựng")
				schedule(slot,e)
			end
		elseif slot and slot.target then
			jobs[slot]=nil
			slot.generation=(slot.generation or 0)+1
			slot.target=nil
			release(slot)
			slot.label.Visible=false
		end
	end
	function shop.unloadGrid()
		for _,c in ipairs(cards) do shop.cardPortrait(c,nil) end
	end
	function glass.repaint() shop.updatePortrait() refresh() end
	function shop.suspend()
		turn=nil
		current.generation+=1
		shop.unloadGrid()
		jobs[current]=nil
		current.target=nil
		release(current)
	end
end

-- Open a fitting room on demand. Only this temporary WorldModel is turned
-- by dragging. The scene camera, the player's rig and its tracks are read-only.
do
	local room=rect(panel,"Studio3D",0,0,730,454,bg,30)
	glass.panel(room,0)
	room.Active=true
	room.Visible=false
	room.ZIndex=10
	local heading=text(room,"StudioTitle",18,12,215,38,"Phòng thử 3D",18)
	local backToShop=btn(room,"StudioBack",0,0,92,38,"Quay lại",tile)
	local box=rect(room,"Backdrop",0,0,100,100,ink,24)
	glass.panel(box,.1)
	local canvas=ui("ViewportFrame",box,{Name="StudioView",Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,BorderSizePixel=0,Active=true,Ambient=rgb(188,188,188),
		LightColor=rgb(255,245,234),LightDirection=Vector3.new(-.46,-.6,.8)})
	-- Neutral studio light, independent of tinted game skyboxes.
	local label=text(room,"StudioNote",15,0,240,28,"",13,lilac)
	label.TextXAlignment=Enum.TextXAlignment.Center
	local prev=btn(room,"PreviousPose",0,0,42,42,"")
	glass.icon(prev,"back",0,0)
	local pose=btn(room,"StudioPose",0,0,130,42,"Đứng",accent)
	local nextPose=btn(room,"NextPose",0,0,42,42,"")
	glass.icon(nextPose,"next",0,0)
	local zoom=btn(room,"StudioZoom",0,0,90,42,"Cận mặt")
	shop.compare=btn(room,"Compare",0,0,102,38,"Xem gốc",slate)
	local tryItem=btn(room,"StudioTry",0,0,94,38,"Thử món",slate)
	local apply=btn(room,"StudioApply",0,0,102,38,"Mặc bộ này",accent)
	local active,finger
	local function camera()
		local p=active
		if not p or not p.center then return end
		local size=canvas.AbsoluteSize
		local aspect=math.max(.25,size.X/math.max(1,size.Y))
		local center=p.center
		local half=math.max(p.extent.Y*.5,math.sqrt(p.extent.X^2+p.extent.Z^2)*.5/aspect)
		if p.close and p.head then
			center=p.head.Position
			half=math.max(p.head.Size.Y*1.25,p.head.Size.X/aspect)
		end
		local dist=half*1.12/math.tan(math.rad(p.camera.FieldOfView/2))
		local angle=p.angle
		local ray=Vector3.new(math.sin(angle)*math.cos(p.tilt),math.sin(p.tilt),-math.cos(angle)*math.cos(p.tilt))
		p.camera.CFrame=CFrame.lookAt(center+ray*dist,center)
	end
	function shop.fitStudio(w,h)
		room.Size=UDim2.fromOffset(w,h)
		heading.Visible=w>=610
		place(heading,18,10,math.max(1,w-477),38)
		local cell=math.min(105,math.floor((w-48)/4))
		local step=cell+6
		place(tryItem,w-12-cell-3*step,10,cell,38)
		place(apply,w-12-cell-2*step,10,cell,38)
		place(shop.compare,w-12-cell-step,10,cell,38)
		place(backToShop,w-12-cell,10,cell,38)
		for _,button in ipairs({tryItem,apply,shop.compare,backToShop}) do button.TextSize=w<610 and 12 or 14 end
		place(box,14,57,w-28,h-151)
		place(label,15,h-92,w-30,28)
		local width=math.min(444,w-28)
		local x=(w-width)/2
		place(prev,x,h-57,44,42)
		place(pose,x+50,h-57,width-200,42)
		place(nextPose,x+width-144,h-57,44,42)
		place(zoom,x+width-94,h-57,94,42)
		camera()
	end
	function shop.closeRoom()
		shop.inspecting=false
		room.Visible=false
		local p=active
		active=nil
		finger=nil
		if not p then return end
		canvas.CurrentCamera=nil
		if p.camera then p.camera:Destroy() end
		dispose(p)
		if p.world then p.world:Destroy() end
	end
	local function cycle(step)
		local p=active
		if not p or not p.choices then return end
		p.index=(p.index-1+step)%#p.choices+1
		local choice=p.choices[p.index]
		glass.say(pose,choice[2])
		p.key=choice[1]
		p.displayed=nil
		if p.errors[p.key] then
			p.errors[p.key]=nil
			if p.tracks[p.key] then p.tracks[p.key]:Destroy() p.tracks[p.key]=nil end
			p.current=nil
		end
		glass.say(label,p.key=="Still" and "Kéo để xoay · Chạm tên dáng để đổi" or "Kéo để xoay · Đang tải chuyển động")
	end
	prev.Activated:Connect(function() cycle(-1) end)
	nextPose.Activated:Connect(function() cycle(1) end)
	pose.Activated:Connect(function() cycle(1) end)
	zoom.Activated:Connect(function()
		if not active then return end
		active.close=not active.close
		glass.say(zoom,active.close and "Toàn thân" or "Cận mặt")
		camera()
	end)
	backToShop.Activated:Connect(shop.closeRoom)
	canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(camera)
	canvas.InputBegan:Connect(function(ev)
		if not active or finger or (ev.UserInputType~=touch and ev.UserInputType~=mouse) then return end
		finger={event=ev,x=ev.Position.X,y=ev.Position.Y,angle=active.angle,tilt=active.tilt}
	end)
	local function build(p,desc)
		shop.motionFields(p,desc)
		local model=shop.buildRig(desc,function() return p~=active end,p.rigType)
		if not model then return end
		p.model=model
		shop.applyStyle(model,p.source,p.items)
		local actor=assert(model:FindFirstChildOfClass("Humanoid"),"Mẫu thiếu Humanoid")
		actor.EvaluateStateMachine=false
		actor.AutoRotate=false
		actor.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
		shop.motionSetup(p,model,actor)
		local root=assert(rootOf(model),"Mẫu thiếu thân")
		for _,v in ipairs(model:GetDescendants()) do
			if v:IsA("BaseScript") or v:IsA("BodyMover") then v:Destroy()
			elseif v:IsA("BasePart") then
				v.Anchored=v==root
				v.CanCollide=false
				v.CanTouch=false
				v.CanQuery=false
			end
		end
		shop.mount(p,canvas,"StudioWorld")
		model:PivotTo(CFrame.new())
		shop.playMood(p)
		local bounds,extent=model:GetBoundingBox()
		p.center=bounds.Position
		p.extent=extent
		p.head=model:FindFirstChild("Head")
		p.camera=ui("Camera",canvas,{Name="StudioCamera",FieldOfView=30})
		canvas.CurrentCamera=p.camera
		-- Standard Roblox R15 references for the fitting room only. Never
		-- substitute a default for a requested pack or a denied paid clip.
		if p.rigType~=Enum.HumanoidRigType.R6 and not next(p.fields) and not next(p.clips) then
			local defaults={Idle=507766666,Walk=507777826,Run=507767714,Jump=507765000,
				Fall=507767968,Swim=507784897,Climb=507765644}
			for name,id in pairs(defaults) do p.clips[name]="rbxassetid://"..id end
		end
		p.choices={}
		if p.emote then table.insert(p.choices,{"Emote","Emote"}) end
		for _,s in ipairs(shop.states) do
			if p.clips[s[1]] or p.fields[s[1]] then table.insert(p.choices,s) end
		end
		table.insert(p.choices,{"Still","Dáng tĩnh"})
		p.index=1
		cycle(0)
		camera()
		p.notice=function(msg) if p==active then glass.say(label,msg) end end
		local function listen(event,fn) table.insert(p.connections,event:Connect(fn)) end
		listen(inputService.InputChanged,function(ev)
			if not finger then return end
			if ev~=finger.event and not (finger.event.UserInputType==mouse
				and ev.UserInputType==Enum.UserInputType.MouseMovement) then return end
			local speed=math.pi/math.max(90,canvas.AbsoluteSize.X*.6)
			p.angle=finger.angle+(ev.Position.X-finger.x)*speed
			p.tilt=math.clamp(finger.tilt+(ev.Position.Y-finger.y)*speed,-.72,.72)
			camera()
		end)
		listen(inputService.InputEnded,function(ev)
			if finger and (ev==finger.event or (ev.UserInputType==mouse and finger.event.UserInputType==mouse)) then finger=nil end
		end)
		listen(inputService.WindowFocusReleased,function() finger=nil end)
		listen(run.PreRender,function(dt)
			if active~=p then return end
			if not shop.inStudio(p) then shop.closeRoom() return end
			local playing=shop.playMotion(p,p.key~="Still" and p.key or nil,dt)
			if playing and p.displayed~=p.key then
				glass.say(label,"Kéo để xoay · Chạm tên dáng để đổi")
			end
			p.displayed=playing and p.key or nil
		end)
	end
	-- Rebuild only the isolated studio model. Never swap the live outfit for A/B.
	local target,original,angle,tilt,trying
	local function open(before,keep)
		if loading or closing or not player.Character then return end
		if keep and active then angle,tilt=active.angle,active.tilt else angle,tilt=.16,.03 end
		shop.closeRoom()
		original=before
		local p={connections={},hidden={},items={},angle=angle,tilt=tilt,char=player.Character,entry=target}
		active=p
		shop.inspecting=true
		menu.Visible=false
		room.Visible=true
		tryItem.Visible=target~=nil and not shop.active(target,preview)
		apply.Visible=false
		shop.compare.Visible=preview~=nil or trying
		glass.say(tryItem,trying and "Bộ hiện tại" or "Thử món")
		glass.say(shop.compare,before and "Xem mới" or "Xem gốc")
		glass.say(zoom,"Cận mặt")
		glass.say(label,"Đang dựng mẫu 3D…")
		glass.say(pose,"Đang tải")
		glass.say(heading,before and "Bản gốc" or "Phòng thử 3D")
		local desc
		local ok,err=pcall(function()
			if not before and trying then
				desc=buildLook(p,target)
				if target.userId and not target.snapshot then target.snapshot=p.base:Clone() end
			elseif not before and preview then
				p.items=table.clone(preview.items)
				p.original=preview.original
				p.source=preview.source
				p.rigType=preview.rigType
				desc=preview.resolved:Clone()
			else
				desc,p.rigType=shop.selfDescription(p.char)
				p.original=true
				p.source=shop.captureStyle(p.char,true)
			end
			if active==p then build(p,assert(desc)) end
			if active==p then apply.Visible=trying and not before and p.camera~=nil end
		end)
		if desc and desc~=p.working then desc:Destroy() end
		if p.working then p.working:Destroy() p.working=nil end
		if active~=p and p.base then p.base:Destroy() p.base=nil end
		if not ok and active==p then shop.closeRoom() issue("Phòng thử",err) end
	end
	shop.inspect.Activated:Connect(function()
		if active or not hero.Visible then return end
		target=#visible>0 and table.clone(selected) or nil
		trying=false
		open(false,false)
	end)
	tryItem.Activated:Connect(function()
		if not active or not active.camera or not tryItem.Visible then return end
		trying=not trying
		open(false,true)
	end)
	apply.Activated:Connect(function()
		if not active or not active.camera or not apply.Visible or not trying or original then return end
		local chosen=target
		shop.closeRoom()
		shop.wear(chosen)
	end)
	shop.compare.Activated:Connect(function()
		if active and active.camera then open(not original,true) end
	end)
	local size=gui.AbsoluteSize
	shop.fitStudio(size.Y>size.X and 386 or 766,size.Y>size.X and 696 or 484)
end

-- Keep all lighting changes local to the outfit. Probe only while visible.
function shop.outfitLight(view,head,blocked)
	local waitFor,blend=0,0
	local fill,key,axis
	local up=Vector3.new(0,48,0)
	-- Sample one nearby point light without enumerating the map.
	local filter,nearColor,nearDir,amount,skip
	local function nearby(pos)
		if glass.light or not OverlapParams then amount=0 return end
		if not filter then
			filter=OverlapParams.new()
			filter.FilterType=Enum.RaycastFilterType.Exclude
			filter.MaxParts=24
		end
		filter.FilterDescendantsInstances={head.Parent,workspace.CurrentCamera}
		local best,delta,lamp,owner=0
		for _,part in ipairs(workspace:GetPartBoundsInRadius(pos,18,filter)) do
			local light=part:FindFirstChildWhichIsA("PointLight",true)
			if light and light.Enabled and light.Range>0 and light.Brightness>0 then
				local mount=light.Parent
				local origin=mount:IsA("Attachment") and mount.WorldPosition or part.Position
				local d=origin-pos
				local dist=d.Magnitude
				if dist>.05 and dist<light.Range then
					local value=(1-dist/light.Range)^2*math.min(light.Brightness,5)
					if value>best then best,delta,lamp,owner=value,d,light,part end
				end
			end
		end
		amount=0
		if lamp and not blocked(pos,delta,owner) then
			nearColor,nearDir,amount=lamp.Color,-delta.Unit,math.min(.65,best*.66)
		end
	end
	local function tone(c,gain,lo,hi)
		return Color3.new(math.clamp(c.R*gain,lo,hi),math.clamp(c.G*gain,lo,hi),math.clamp(c.B*gain,lo,hi))
	end
	local function sample()
		local sun=lighting:GetSunDirection()
		local day=math.clamp((sun.Y+.12)*2,0,1)
		local src=day>.5 and sun or lighting:GetMoonDirection()
		local pos=head.Position
		local roof=blocked(pos,up)
		local shade=roof or (day>.5 and lighting.GlobalShadows and blocked(pos,src*144))
		local power=math.clamp((lighting.Brightness or 2)*.5,0,1.3)
		local exposure=2^math.clamp((lighting.ExposureCompensation or 0)*.32,-.4,.32)
		local ambient=lighting.Ambient:Lerp(lighting.OutdoorAmbient,roof and .1 or .8)
		local bounce=rgb(136,136,136):Lerp(rgb(176,176,176),day)
		local neutral=ambient.R*.213+ambient.G*.715+ambient.B*.072
		ambient=ambient:Lerp(Color3.new(neutral,neutral,neutral),.75)
		fill=tone(ambient:Lerp(bounce,.57),exposure,.29,.74)
		local direct=rgb(170,170,170):Lerp(rgb(255,250,243),day)
		local shift=lighting.ColorShift_Top
		if shift then direct=direct:Lerp(shift,math.max(shift.R,shift.G,shift.B)*.38) end
		key=tone(direct,(.38+.59*power)*(shade and .64 or 1)*exposure,.2,1)
		-- Keep the light above the horizon through dawn and dusk.
		axis=Vector3.new(-src.X,-math.max(src.Y,.32),-src.Z).Unit
		skip=not skip
		if skip or glass.light then
			if not pcall(nearby,pos) then amount=0 end
		end
		if amount and amount>0 then
			local weight=amount*(shade and 1 or 1-day*.72)
			fill=fill:Lerp(nearColor,weight*.28)
			key=key:Lerp(nearColor,weight)
			local mixed=axis:Lerp(nearDir,weight)
			if mixed.Magnitude>.1 then axis=mixed.Unit end
		end
	end
	return function(dt)
		if not lighting.OutdoorAmbient then return end
		dt=math.clamp(dt or 1/60,0,.1)
		waitFor=waitFor-dt
		if waitFor<=0 then
			waitFor=glass.light and .55 or .22
			local first=not key
			if not pcall(sample) then waitFor=2 return end
			if first then
				view.Ambient,view.LightColor,view.LightDirection=fill,key,axis
				return
			end
		end
		if not axis then return end
		blend=blend+dt
		if blend<(glass.light and .065 or .032) then return end
		local t=1-math.exp(-blend*7)
		blend=0
		view.Ambient=view.Ambient:Lerp(fill,t)
		view.LightColor=view.LightColor:Lerp(key,t)
		view.LightDirection=view.LightDirection:Lerp(axis,t).Unit
	end
end

-- Warm the selected outfit's image assets only, without blocking equip or requiring every URL to load.
function shop.warmImages(p)
	local ids,seen={},{}
	for _,v in ipairs(p.model:GetDescendants()) do
		local id
		if v:IsA("MeshPart") then id=v.TextureID
		elseif v:IsA("SpecialMesh") then id=v.TextureId
		elseif v:IsA("Decal") then id=v.Texture
		elseif v:IsA("Shirt") then id=v.ShirtTemplate
		elseif v:IsA("Pants") then id=v.PantsTemplate
		elseif v:IsA("ShirtGraphic") then id=v.Graphic end
		if id and id~="" and not seen[id] then
			seen[id]=true
			table.insert(ids,id)
		end
	end
	if #ids>0 then
		task.defer(function()
			if p.ended then return end
			pcall(function() game:GetService("ContentProvider"):PreloadAsync(ids) end)
		end)
	end
end
-- The pose driver stays in WorldModel. Only inert geometry enters the camera's scene.
function shop.makeScene(p)
	assert(p.model~=p.char and p.model~=player.Character,"Expected isolated rig")
	assert(p.model.Archivable~=false and p.model.Clone,"Preview cannot be copied")
	local bones={}
	for i,v in ipairs(p.parts) do v:SetAttribute("BhubPart",i) end
	for _,v in ipairs(p.model:GetDescendants()) do
		if v:IsA("Bone") then
			table.insert(bones,v)
			v:SetAttribute("BhubBone",#bones)
		end
	end

	local copy=assert(p.model:Clone())
	assert(copy~=p.model and copy~=p.char and not copy.Parent)
	copy.Name="AvatarStudioVisual"
	p.visuals=copy
	local targets,poses={},{}
	local rig=assert(copy:FindFirstChildOfClass("Humanoid"))
	rig.RequiresNeck=false
	rig.EvaluateStateMachine=false
	rig.BreakJointsOnDeath=false
	rig.AutoRotate=false
	rig.AutomaticScalingEnabled=false
	rig.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	-- Preserve the rig hierarchy used for binding layered meshes, without
	-- enabling any mechanical link. All motion still comes from the driver.
	for _,v in ipairs(copy:GetDescendants()) do
		if p.layered and (v:IsA("Motor6D") or v:IsA("Weld")) and v.Part0 and v.Part1
			and v.Part0:IsDescendantOf(copy) and v.Part1:IsDescendantOf(copy) then
			v.Enabled=false
		elseif v:IsA("JointInstance") or v:IsA("WeldConstraint") or v:IsA("Constraint")
			or v:IsA("BodyMover") or v:IsA("ControllerManager") or v:IsA("BaseScript")
			or v:IsA("Animator") or v:IsA("LuaSourceContainer") or v:IsA("Sound")
			or v:IsA("ProximityPrompt") or v:IsA("ClickDetector") or v:IsA("LayerCollector")
			or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Light") then
			v:Destroy()
		end
	end
	for _,v in ipairs(copy:GetDescendants()) do
		if v:IsA("BasePart") then
			local i=v:GetAttribute("BhubPart")
			assert(p.parts[i] and not targets[i])
			targets[i]=v
			v.Anchored=true
			v.CanCollide=false
			v.CanTouch=false
			v.CanQuery=false
			v.Massless=true
			v.CastShadow=v.Name~="HumanoidRootPart"
			v.LocalTransparencyModifier=0
		elseif v:IsA("Bone") then
			table.insert(poses,{assert(bones[v:GetAttribute("BhubBone")]),v})
		end
	end
	for i in ipairs(p.parts) do assert(targets[i]) end
	assert(#bones==#poses)
	-- No running controller or enabled joint in the scene copy.
	for _,part in ipairs(targets) do
		assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery)
	end
	local previous={}
	local head=p.model:FindFirstChild("Head")
	local visualHead=copy:FindFirstChild("Head")
	local face=head and head:FindFirstChildOfClass("FaceControls")
	local display=visualHead and visualHead:FindFirstChildOfClass("FaceControls")
	local expression
	if face and display then
		local keys={}
		for name in ("ChinRaiser ChinRaiserUpperLip Corrugator EyesLookDown EyesLookLeft EyesLookRight EyesLookUp FlatPucker "
			.."Funneler JawDrop JawLeft JawRight LipPresser LipsTogether LowerLipSuck MouthLeft MouthRight Pucker TongueDown "
			.."TongueOut TongueUp UpperLipSuck"):gmatch("%w+") do table.insert(keys,name) end
		for suffix in ("BrowLowerer CheekPuff CheekRaiser Dimpler EyeClosed EyeUpperLidRaiser InnerBrowRaiser LipCornerDown "
			.."LipCornerPuller LipStretcher LowerLipDepressor NoseWrinkler OuterBrowRaiser UpperLipRaiser"):gmatch("%w+") do
			table.insert(keys,"Left"..suffix)
			table.insert(keys,"Right"..suffix)
		end
		local last={}
		expression=function()
			for _,key in ipairs(keys) do
				local value=face[key]
				if value~=last[key] then display[key]=value last[key]=value end
			end
		end
	end
	local invalid=false
	local function internal(part)
		if not part or not part:IsDescendantOf(copy) then return false end
		local id=part:GetAttribute("BhubPart")
		return id~=nil and targets[id]==part and part.Anchored and not part.CanCollide
			and not part.CanTouch and not part.CanQuery
	end
	local function added(v)
		-- Roblox can supply a fresh AccessoryWeld after loading a mesh.
		-- Permit only disabled links between two known, anchored display parts.
		local a,b
		if v:IsA("JointInstance") or v:IsA("WeldConstraint") then
			a,b=v.Part0,v.Part1
		elseif v:IsA("RigidConstraint") or v:IsA("AnimationConstraint") then
			a=v.Attachment0 and v.Attachment0.Parent
			b=v.Attachment1 and v.Attachment1.Parent
		end
		if internal(a) and internal(b) then
			v.Enabled=false
			return
		end
		if v:IsA("BasePart") or v:IsA("BodyMover") or v:IsA("Constraint")
			or v:IsA("JointInstance") or v:IsA("WeldConstraint") or v:IsA("BaseScript") then
			invalid="Unexpected "..v.ClassName
			copy.Parent=nil
		end
	end
	p.visualGuard=copy.DescendantAdded:Connect(added)
	p.present=function(show)
		assert(not invalid,invalid or "Visual contents changed")
		local owner=show and p.sceneCamera or nil
		if owner then
			local origin=p.root.CFrame.Position
			if expression and not pcall(expression) then expression=nil end
			for i,v in ipairs(targets) do
				assert(v:IsDescendantOf(copy) and v.Anchored and not v.CanCollide and not v.CanTouch and not v.CanQuery,
					"Invalid visual part")
				-- Camera occlusion scripts may have faded a stationary display part.
				if v.LocalTransparencyModifier~=0 then v.LocalTransparencyModifier=0 end
				local cf=p.parts[i].CFrame+origin
				if previous[i]~=cf then
					v.CFrame=cf
					previous[i]=cf
				end
			end
			for _,pair in ipairs(poses) do
				local pose=pair[1].Transform
				if pair[3]~=pose then
					pair[2].Transform=pose
					pair[3]=pose
				end
			end
		end
		if copy.Parent~=owner then
			copy.Parent=owner
			if owner then
				for _,v in ipairs(targets) do
					assert(v.Anchored and not v.CanCollide and not v.CanTouch and not v.CanQuery)
				end
			end
		end
		assert(not invalid and copy.Parent==owner,invalid or "Camera unavailable")
	end
end
function shop.dropScene(p)
	p.present=nil
	if p.visualGuard then p.visualGuard:Disconnect() p.visualGuard=nil end
	if p.visuals then
		p.visuals:Destroy()
		p.visuals=nil
	end
end
local function prepare(p)
	local model,char=p.model,p.char
	-- Apply the experience's uniform avatar scale only to the private model.
	-- Body proportions from the chosen description are already baked into it.
	pcall(function()
		local size=char:GetScale()
		if size>0 and size<math.huge and math.abs(size-1)>.001 then
			model:ScaleTo(model:GetScale()*size)
		end
	end)
	local root,anchor=rootOf(char),rootOf(model)
	assert(root,"Avatar chưa có phần thân")
	assert(anchor,"Bộ tải về chưa có phần thân")
	p.root=root
	local hum=char:FindFirstChildOfClass("Humanoid")
	local rig=model:FindFirstChildOfClass("Humanoid")
	local classic=(hum and hum.RigType==Enum.HumanoidRigType.R6) or char:FindFirstChild("Torso")~=nil
	local head=char:FindFirstChild("Head") or root
	local targetR6=rig and rig.RigType==Enum.HumanoidRigType.R6 or model:FindFirstChild("Torso")~=nil
	local chain=targetR6 and shop.r6Chain or skeleton
	local function clearance(m,h,part,r6)
		if not h or part.Name~="HumanoidRootPart" then return 0 end
		local leg=r6 and (m:FindFirstChild("Left Leg") or m:FindFirstChild("Right Leg"))
		return math.max(.01,part.Size.Y*.5+h.HipHeight+(leg and leg.Size.Y or 0))
	end
	local function heights()
		local from=clearance(char,hum,root,classic)
		local to=clearance(model,rig,anchor,targetR6)
		if from<=0 or to<=0 then return 0,1 end
		return to-from,math.clamp(to/from,.04,24)
	end
	local rise,factor=heights()
	model.Name="BhubLocalPreview"
	if rig then
		pcall(function() rig.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end)
		rig.EvaluateStateMachine=false
		rig.RequiresNeck=false
		rig.BreakJointsOnDeath=false
		pcall(function() rig.AutoRotate=false end)
	end
	p.stage="Chuẩn bị mẫu"
	if (p.motion or p.mood) and rig then
		p.humanoid=hum
		shop.motionSetup(p,model,rig)
	end
	for _,o in ipairs(model:GetDescendants()) do
		if o:IsA("BasePart") then
			o.Anchored=true
			o.CanCollide=false
			o.CanTouch=false
			o.CanQuery=false
			o.CastShadow=false
			o.LocalTransparencyModifier=0
			p.parts[#p.parts+1]=o
		elseif o:IsA("BaseScript") or (o:IsA("Animator") and not p.animator) then
			o:Destroy()
		end
	end
	assert(#p.parts>1,"Mẫu không có đủ bộ phận")
	local offset=Vector3.new(0,rise,0)
	local links={}
	local joints={}
	for _,joint in ipairs(model:GetDescendants()) do
		if joint:IsA("Motor6D") and joint.Part1 and joint.Part0 then joints[joint.Part1]=joint end
	end
	local sourceJoints={}
	if classic==targetR6 then
		for _,v in ipairs(char:GetDescendants()) do
			if v:IsA("Motor6D") and v.Part1 and v.Part0 then sourceJoints[v.Part1]=v end
		end
	end
	local partial,rootDriven=false,false
	p.stage="Đọc dáng"
	for _,j in ipairs(chain) do
		local target=model:FindFirstChild(j[1])
		local base=model:FindFirstChild(j[2])
		local key=j[3].."RigAttachment"
		local a=base and base:FindFirstChild(key)
		local b=target and target:FindFirstChild(key)
		if j[3]=="Root" and base and not a then a=base:FindFirstChild("RootAttachment") end
		local src=char:FindFirstChild(classic~=targetR6 and j[4] or j[1])
		local joint=joints[target]
		local live=sourceJoints[src]
		-- Transfer joint-space rotation, preserving the destination rig's
		-- authored pivots. Only displacement is scaled, never angles.
		if joint and live and joint.Part0==base and live.Part0.Name==j[2] then
			links[#links+1]={base,target,src,motor=live,c0=joint.C0,inv=joint.C1:Inverse()}
			if j[3]=="Root" then rootDriven=true end
		elseif a and b and src and src:IsA("BasePart") and a:IsA("Attachment") and b:IsA("Attachment") then
			links[#links+1]={base,target,src,a.Position,b.Position}
		elseif joint and joint.Part0==base and src and src:IsA("BasePart") then
			links[#links+1]={base,target,src,joint.C0.Position,joint.C1.Position}
		elseif targetR6 and target and base and src and src:IsA("BasePart") then
			links[#links+1]={base,target,src,base.CFrame:ToObjectSpace(target.CFrame).Position,Vector3.new(0,0,0)}
		elseif not classic and target and base and target:IsA("BasePart") and base:IsA("BasePart") then
			links[#links+1]={base,target,rest=base.CFrame:ToObjectSpace(target.CFrame)}
			partial=true
		end
	end
	-- The only moving objects we write to belong to a private, anchored preview.
	-- Cache neutral transforms before disabling its mechanical joints.
	local offsets,indices,followers,transforms={},{},{},{}
	for i,part in ipairs(p.parts) do
		indices[part]=i
		offsets[i]=anchor.CFrame:ToObjectSpace(part.CFrame)
	end
	local mechanics,mounted={},{}
	local function follow(body,h,relative)
		if mounted[h] then return end
		mounted[h]=true
		followers[#followers+1]={indices[body],indices[h],relative}
	end
	for _,joint in ipairs(model:GetDescendants()) do
		if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
			local a,b=joint.Part0,joint.Part1
			if a and b and indices[a] and indices[b] then
				if a.Parent~=model then a,b=b,a end
				if a.Parent==model and b.Parent~=model then
					local rel=a.CFrame:ToObjectSpace(b.CFrame)
					if joint:IsA("Weld") then
						if a==joint.Part0 then rel=joint.C0*joint.C1:Inverse()
						else rel=joint.C1*joint.C0:Inverse() end
					end
					follow(a,b,rel)
				end
			end
			if joint.Enabled then mechanics[#mechanics+1]=joint end
			joint.Enabled=false
		elseif joint:IsA("Constraint") then
			if joint:IsA("RigidConstraint") then
				local a,b=joint.Attachment0,joint.Attachment1
				if a and b and indices[a.Parent] and indices[b.Parent] then
					if a.Parent.Parent~=model then a,b=b,a end
					if a.Parent.Parent==model and b.Parent.Parent~=model then
						follow(a.Parent,b.Parent,a.CFrame*b.CFrame:Inverse())
					end
				end
			end
			if joint.Enabled then mechanics[#mechanics+1]=joint end
			joint.Enabled=false
		elseif joint:IsA("BodyMover") then
			joint:Destroy()
		end
	end
	-- Some catalog meshes arrive before their AccessoryWeld. Keep the
	-- imported offset in body space if the asset supplies no socket at all.
	for _,h in ipairs(p.parts) do
		local acc=h.Parent
		if acc and acc:IsA("Accessory") and h:FindFirstChildOfClass("WrapLayer") then
			p.layered=true
			if not mounted[h] then
				local kind=tostring(acc.AccessoryType):match("(%w+)$")
				local mount=({Sweater="UpperTorso",Jacket="UpperTorso",Shirt="UpperTorso",TShirt="UpperTorso",
					Pants="LowerTorso",Shorts="LowerTorso",DressSkirt="LowerTorso",LeftShoe="LeftFoot",
					RightShoe="RightFoot",Hair="Head"})[kind]
				local body=mount and (model:FindFirstChild(mount) or model:FindFirstChild("Torso"))
				if indices[body] then follow(body,h,body.CFrame:ToObjectSpace(h.CFrame)) end
			end
		end
	end
	for _,pair in ipairs(links) do
		pair[1],pair[2]=indices[pair[1]],indices[pair[2]]
	end
	p.dynamic=#links==#chain
	if partial then p.partial=true end
	p.rig=targetR6 and "R6" or (hum and "R15" or "Tùy biến")
	local rootIndex=indices[anchor]
	-- A WorldModel inside a passive ScreenGui has no physics connection to Workspace.
	-- Only the local display camera and the generated mesh parts are updated.
	p.layer=ui("ScreenGui",parent,{Name="BhubOutfit",ResetOnSpawn=false,DisplayOrder=-12,
		IgnoreGuiInset=true,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false})
	local view=ui("ViewportFrame",p.layer,{Name="OutfitView",Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,BorderSizePixel=0,Active=false,Interactable=false,Selectable=false,
		Visible=false,Ambient=rgb(183,183,183),LightColor=rgb(250,247,243),
		LightDirection=Vector3.new(-.5,-1,-.45)})
	local mirror=ui("Camera",view,{Name="OutfitCamera"})
	view.CurrentCamera=mirror
	local ray=RaycastParams.new()
	ray.FilterType=Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances={char}
	ray.IgnoreWater=true
	-- Sample the camera after the default character and camera controllers.
	-- The preview and camera share the same local origin to avoid large world coordinates.
	local tooNear=false
	local accepted,elapsed,samples=nil,0,0
	-- A character at contact distance can fill every limb ray at once.
	-- Ignore just that rig for camera rays, then keep looking for solid geometry.
	local function touchingActor(obj)
		local actor=obj:FindFirstAncestorOfClass("Model")
		while actor do
			if actor:FindFirstChildOfClass("Humanoid") then
				local other=rootOf(actor)
				if other and other.Position and other.Size then
					local reach=math.clamp((root.Size.X+other.Size.X)*1.25,3,8)
					if (other.Position-root.Position).Magnitude<=reach then return actor end
				end
				return nil
			end
			actor=actor:FindFirstAncestorOfClass("Model")
		end
	end
	local function obscured(origin,delta,owner,cameraRay)
		local skip
		local blocker
		for _=1,5 do
			local hit=workspace:Raycast(origin,delta,ray)
			local obj=hit and hit.Instance
			if not obj or obj==owner then break end
			if not obj:IsA("BasePart") then blocker=obj break end
			local opacity=(1-obj.Transparency)*(1-(obj.LocalTransparencyModifier or 0))
			local glassPane=Enum.Material and obj.Material==Enum.Material.Glass and opacity<1
			-- Doors also use tinted plastic and meshes. Keep lighting probes separate.
			local clear=glassPane or opacity<=(cameraRay and .8 or .15)
			local omit
			if clear then omit=obj elseif cameraRay then omit=touchingActor(obj) end
			if not omit then blocker=obj break end
			skip=skip or {char,p.sceneCamera}
			skip[#skip+1]=omit
			ray.FilterDescendantsInstances=skip
		end
		if skip then ray.FilterDescendantsInstances={char,p.sceneCamera} end
		return blocker~=nil,blocker
	end
	local syncLight=shop.outfitLight(view,head,obscured)
	-- Round both margins to whole pixels, preserving the original optical center.
	local radius,rx,ry,steady=0,1,1,0
	for _,part in ipairs(p.parts) do
		if part.Size and part.Size.Magnitude and part.Position then
			radius=math.max(radius,(part.Position-anchor.Position).Magnitude+part.Size.Magnitude*.5)
		end
	end
	radius=radius*1.45
	view.AnchorPoint=Vector2.new(.5,.5)
	view.Position=UDim2.fromScale(.5,.5)
	local function fitProjection(camera,point,dt)
		local size=camera.ViewportSize
		local x,y=1,1
		local r=radius+math.abs(rise)
		local half=math.tan(math.rad(camera.FieldOfView)*.5)
		if size and size.X>0 and size.Y>0 and point.X and r>0 and point.Z>r then
			local projected=r*size.Y*.5/half
			local function cover(c,n)
				local bounds=(math.abs(c-.5*n)*point.Z+projected)/(point.Z-r)
				local pad=glass.light and 24 or 40
				local margin=math.max(0,math.floor((n*.5-math.max(96,bounds+pad))/32)*32)
				return 1-2*margin/n
			end
			x=cover(point.X,size.X)
			if point.Y then y=cover(point.Y,size.Y) end
		end
		if x>rx or y>ry then
			x,y=math.max(x,rx),math.max(y,ry)
			steady=0
		elseif x<rx or y<ry then
			steady=steady+(dt or 0)
			if steady<.65 then x,y=rx,ry else steady=0 end
		else steady=0 end
		if x~=rx or y~=ry then
			rx,ry=x,y
			view.Size=UDim2.fromScale(x,y)
		end
		local fov=ry==1 and camera.FieldOfView or math.deg(2*math.atan(half*ry))
		if not mirror.FieldOfView or math.abs(mirror.FieldOfView-fov)>.001 then mirror.FieldOfView=fov end
	end

	-- Probe the aligned rig in world coordinates. Welded accessories
	-- inherit the visibility of their mount, including hats and glasses.
	local probes,hidden={},{}
	for _,part in ipairs(p.parts) do
		if part.Parent==model and part~=anchor then
			probes[#probes+1]={part=part}
		end
	end
	local cursor=1
	local function coverPart(part,blocked)
		if blocked then
			if hidden[part]==nil then
				hidden[part]=part.LocalTransparencyModifier
				part.LocalTransparencyModifier=1
			end
		elseif hidden[part]~=nil or part.LocalTransparencyModifier~=0 then
			part.LocalTransparencyModifier=0
			hidden[part]=nil
		end
	end
	function p.clip()
		if #probes==0 then return end
		local origin=p.sceneCamera:GetRenderCFrame().Position
		local delta=root.Position-origin
		local budget=not view.Visible and #probes or (glass.light and 4 or 8)
		for _=1,math.min(budget,#probes) do
			local probe=probes[cursor]
			cursor=cursor%#probes+1
			local part=probe.part
			local blocked=obscured(origin,delta+part.Position,nil,true)
			if blocked then
				probe.clear=0
				coverPart(part,true)
			elseif hidden[part] or part.LocalTransparencyModifier~=0 then
				probe.clear=(probe.clear or 0)+1
				if probe.clear>=2 then coverPart(part,false) end
			end
		end
		for _,pair in ipairs(followers) do
			coverPart(p.parts[pair[2]],hidden[p.parts[pair[1]]]~=nil)
		end
	end
	local function inView(dt)
		p.covered=false
		local camera=workspace.CurrentCamera
		if not camera then return false end
		if p.sceneCamera~=camera then
			p.sceneCamera=camera
			ray.FilterDescendantsInstances={char,camera}
		end
		local camCF=camera:GetRenderCFrame()
		local headDelta=head.Position-camCF.Position
		local proximity=math.clamp(head.Size.Y,.15,1.65)
		-- Camera collision at a doorway can push the lens close to the head
		-- while focus is still in third person. Only hide inside the head
		-- or when the camera is actually zoomed in to first person.
		local zoom=camera.Focus and (camera.Focus.Position-camCF.Position).Magnitude
		local limit=proximity*(tooNear and 1.35 or .8)
		if zoom and zoom>1 then limit=proximity*(tooNear and .62 or .5) end
		tooNear=headDelta.Magnitude<limit
		if p.present then return not tooNear end
		local point=camera:WorldToViewportPoint(root.Position)
		if tooNear or point.Z<=0 then
			accepted,elapsed,samples=false,0,0
			return false
		end
		local torsoDelta=root.Position-camCF.Position
		local torsoBlocked,hit=obscured(camCF.Position,torsoDelta,nil,true)
		local clear=not (torsoBlocked and obscured(camCF.Position,headDelta,nil,true))
		-- Keep the real rig masked behind a passing character. Limb probes
		-- still hide the copy wherever the other character is closer.
		if not clear and hit then
			local actor=hit:FindFirstAncestorOfClass("Model")
			if actor and actor:FindFirstChildOfClass("Humanoid") then clear=true end
		end
		if accepted==nil or clear==accepted then
			accepted,elapsed,samples=clear,0,0
		else
			elapsed=elapsed+math.min(dt or 1/60,0.05)
			samples=samples+1
			if samples>=3 and elapsed>=(clear and .12 or .085) then
				accepted,elapsed,samples=clear,0,0
			end
		end
		if not accepted then p.covered=true return false end
		syncLight(dt)
		fitProjection(camera,point,dt)
		mirror.CFrame=camCF-root.CFrame.Position
		return true
	end
	local pelvis=not targetR6 and char:FindFirstChild("LowerTorso")
	local lowerSocket=pelvis and pelvis:FindFirstChild("RootRigAttachment")
	local rootSocket=root:FindFirstChild("RootRigAttachment")
	local written={}
	local function align(dt)
		local h,newFactor=heights()
		if h~=rise then rise=h offset=Vector3.new(0,rise,0) end
		factor=newFactor
		local cf=root.CFrame.Rotation+offset
		if p.animator and (p.motion or p.playing) and model.Parent then
			local key=shop.movement(p)
			if key~="Emote" and (not p.motion or not p.fields[key]) then key=nil end
			local playing=shop.playMotion(p,key,dt)
			if p.playing~=playing then
				p.playing=playing
				table.clear(written)
				for _,part in ipairs(p.parts) do part.Anchored=not playing or part==anchor end
				for _,joint in ipairs(mechanics) do joint.Enabled=playing end
			end
			if playing then
				anchor.CFrame=cf
				return
			end
		end
		-- Preserve authored hip translation (walk bob, emotes) as well as joint rotations.
		if p.dynamic and not forceStatic and not rootDriven and pelvis and lowerSocket and rootSocket then
			local d=pelvis.CFrame:PointToWorldSpace(lowerSocket.Position)-root.CFrame:PointToWorldSpace(rootSocket.Position)
			if d.Magnitude<root.Size.Y*2 then cf=cf+d*factor end
		end
		-- Compute the entire pose from one snapshot. Never integrate the previous
		-- frame or use a physical weld from the preview to the live character.
		for i,relative in ipairs(offsets) do transforms[i]=cf*relative end
		transforms[rootIndex]=cf
		if p.dynamic and not forceStatic then
			for _,pair in ipairs(links) do
				local parentCF=transforms[pair[1]]
				if pair.rest then
					transforms[pair[2]]=parentCF*pair.rest
				elseif pair.motor and pair.motor.Part0 and pair.motor.Part1 then
					local m=pair.motor
					local pose=m.Transform
					local translation=pose.Position
					if translation.Magnitude>root.Size.Y*2 then translation=Vector3.new(0,0,0) end
					transforms[pair[2]]=parentCF*pair.c0*(pose.Rotation+translation*factor)*pair.inv
				elseif pair.motor then
					transforms[pair[2]]=parentCF*pair.c0*pair.inv
				else
					local rot=pair[3].CFrame.Rotation
					local pos=parentCF:PointToWorldSpace(pair[4])-rot:VectorToWorldSpace(pair[5])
					transforms[pair[2]]=CFrame.new(pos)*rot
				end
			end
		end
		for _,pair in ipairs(followers) do
			transforms[pair[2]]=transforms[pair[1]]*pair[3]
		end
		for i,part in ipairs(p.parts) do
			if written[i]~=transforms[i] then
				part.CFrame=transforms[i]
				written[i]=transforms[i]
			end
		end
	end
	p.inView=inView
	p.stage="Đặt mẫu"
	p.align=align
	local ok,err=pcall(align)
	if not ok then
		if not p.dynamic or forceStatic then error(err) end
		p.dynamic=false
		p.stage="Dáng tĩnh"
		align()
	end
	-- The pose driver always stays isolated. If the scene cannot be
	-- copied exactly, keep the existing viewport fallback.
	local ready,why=pcall(shop.makeScene,p)
	if not ready then
		shop.dropScene(p)
		p.fallback=tostring(why)
		if p.layered or p.model.Clone then p.retries=1 p.retryIn=.35 end
	end
	shop.mount(p,view,"DisplayWorld")
	shop.warmImages(p)
	shop.playMood(p)
end
-- Read effective slots after composition. A base accessory is listed only when
-- it is still present. Removals rebuild a private copy, never the game rig.
do
	local identity,items=nil,{}
	local function inventory()
		local key=preview or player.Character
		if identity==key then return items end
		identity=key
		items={}
		if not key then return items end
		local fields={}
		local known={}
		local function append(e)
			if known[e.id] then return end
			known[e.id]=true
			items[#items+1]=e
		end
		for _,e in ipairs(preview and preview.items or {}) do
			append(e)
			if e.assetId then fields[e.assetId]=true end
			for _,id in pairs(e.fields or {}) do fields[id]=true end
			for _,id in pairs(e.pair or {}) do fields[id]=true end
		end
		local d=preview and preview.resolved
		if not d then
			local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if h then pcall(function() d=h:GetAppliedDescription() end) end
		end
		local function base(k,id,field)
			if not k or not id or id<=0 or fields[id] then return end
			local e={kind=k,assetId=id,id="asset:"..id,title=shop.types[k][2],component=true,baseSlot=field or "accessory"}
			append(e)
		end
		if d then
			for _,kind in ipairs({"Shirt","Pants","TShirt","Face","Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg",
				"IdleAnimation","WalkAnimation","RunAnimation","SwimAnimation","ClimbAnimation","JumpAnimation","FallAnimation","MoodAnimation"}) do
				local prop=shop.types[kind][3]
				base(kind,d[prop],prop)
			end
			for _,a in ipairs(d:GetAccessories(true)) do
				local name=tostring(a.AccessoryType):match("(%w+)$")
				for k,t in pairs(shop.types) do
					if t[4] and t[4]==name then base(k,a.AssetId) break end
				end
			end
			if not preview then d:Destroy() end
		else identity=nil end
		return items
	end
	shop.inventory=inventory
	function shop.reconcile()
		shop.updatePortrait()
		local list=inventory()
		shop.tray.Visible=wardrobe.Visible and preview~=nil and #list>0
		dot.Visible=wardrobe.Visible and not shop.tray.Visible
		message.Visible=wardrobe.Visible and not shop.tray.Visible
		glass.say(shop.worn,"Đang mặc")
		if #list>0 then shop.worn.Text=glass.translate("Đang mặc").."  ·  "..#list end
		local shown,count={},0
		for _,item in ipairs(shop.icons) do item.entry=nil end
		for _,e in ipairs(list) do
			local label=shop.layerLabels[e.kind]
			if label and not shown[label] then
				count+=1
				shown[label]=true
				local item=shop.icons[count]
				item.entry=e
				glass.say(item.button,label)
				if count==#shop.icons then break end
			end
		end
		if count==0 then
			shop.tray.Visible=false
			message.Visible=wardrobe.Visible
			dot.Visible=wardrobe.Visible
		end
		shop.placeLayers(shop.layerWidth or 206)
	end
	function shop.updateLanguage()
		shop.reconcile()
		if wardrobe.Visible then
			title.Text=shop.name(selected)
			draw()
		end
	end
	local function view(e)
		if not wardrobe.Visible or loading then return end
		shelf=4
		show("picks")
		if e and table.find(visible,e) then selectEntry(e) end
	end
	shop.worn.Activated:Connect(function() view() end)
	for _,item in ipairs(shop.icons) do
		local slot=item
		slot.button.Activated:Connect(function() view(slot.entry) end)
	end
end

shop.past,shop.future={},{}
function shop.pushLook(stack,look)
	table.insert(stack,look)
	if #stack>20 then table.remove(stack,1).base:Destroy() end
end
function shop.emptyLooks(stack)
	for _,look in ipairs(stack) do look.base:Destroy() end
	table.clear(stack)
end
local function snapshot(p,id,name)
	return {saved=true,id=id,title=name,base=p.base:Clone(),
		items=table.clone(p.items),source=p.source,original=p.original,fromAccount=p.fromAccount}
end
local function bind(p)
	local char=p.char
	local function mask(part)
		if p.hidden[part]~=nil or not (part:IsA("BasePart") or part:IsA("Decal")) then return end
		if part:FindFirstAncestorOfClass("Tool") then return end
		p.hidden[part]=part.LocalTransparencyModifier
		part.LocalTransparencyModifier=1
	end
	local function unmask(part)
		local old=p.hidden[part]
		p.hidden[part]=nil
		if old~=nil and part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=old end
	end
	local function connect(event,fn)
		p.connections[#p.connections+1]=event:Connect(fn)
	end
	local function frame(dt)
		-- A transient camera rebuild must not permanently switch to the fallback.
		if p.retryIn and not shop.inspecting then
			p.retryIn-=dt or 1/60
			if p.retryIn<=0 then
				p.retryIn=nil
				local ready,err=pcall(shop.makeScene,p)
				if ready then p.fallback=nil else shop.dropScene(p) p.fallback=tostring(err) end
			end
		end
		local visibleNow=not shop.inspecting and p.inView(dt)
		if visibleNow then p.align(dt) end
		local ok,reason=true,nil
		if p.present then ok,reason=pcall(p.present,visibleNow) end
		if not ok then
			p.fallback=tostring(reason)
			p.lastFallback=p.fallback
			warn("Avatar Studio · Scene: "..p.fallback)
			shop.dropScene(p)
			if not p.fallback:find("Unexpected ",1,true) and (p.retries or 0)<2 then
				p.retries=(p.retries or 0)+1
				p.retryIn=p.retries==1 and .25 or 1.5
			end
			visibleNow=not shop.inspecting and p.inView(dt)
			if visibleNow then p.align(0) end
		end
		if visibleNow and not p.present then p.clip() end
		-- Occlusion controls the overlay, not the user's chosen outfit.
		local masked=visibleNow or (not shop.inspecting and p.covered==true)
		if masked then
			if not p.shown then
				for _,part in ipairs(char:GetDescendants()) do mask(part) end
			else
				for part in pairs(p.hidden) do
					if part.LocalTransparencyModifier~=1 then part.LocalTransparencyModifier=1 end
				end
			end
		elseif p.shown then
			for part in pairs(p.hidden) do unmask(part) end
		end
		p.shown=masked
		local overlay=visibleNow and not p.present
		if p.view.Visible~=overlay then p.view.Visible=overlay end
	end
	p.stage="Đồng bộ góc nhìn"
	frame()
	connect(char.DescendantAdded,function(part) if p.shown then mask(part) end end)
	connect(char.DescendantRemoving,unmask)
	p.stage="Đồng bộ"
	p.binding="Bhub_Outfit_"..tostring(player.UserId).."_"..tostring(wearID)
	run:BindToRenderStep(p.binding,Enum.RenderPriority.Last.Value-1,function(dt)
		if preview~=p then return end
		if player.Character~=char or not p.root.Parent or not shop.inStudio(p) or p.layer.Parent~=parent then
			local last=snapshot(preview,preview.entry.id,preview.entry.title)
			last.transient=true
			clearPreview()
			if player.Character~=char or not p.root.Parent then resumeLook=last end
			status("Đã trở về nhân vật gốc.")
			return
		end
		local ok,err=pcall(frame,dt)
		if not ok then clearPreview() issue("Đồng bộ",err) end
	end)
end
local function wear(entry)
	if closing or loading or (shop.applied and shop.applied.busy) or not entry then return end
	if not entry.transient and preview and not entry.kind and (preview.entry.id==entry.id or preview.savedKey==entry.id) then
		if clearPreview()~=false then status("Đã về trang phục gốc.") end
		return
	end
	local char=player.Character
	if not char then status("Chờ nhân vật xuất hiện.",true) return end
	resumeLook=nil
	wearID=wearID+1
	local token=wearID
	local function stale() return closing or token~=wearID or char~=player.Character end
	local p={entry=entry,savedKey=entry.saved and entry.id or nil,char=char,stage="Phối đồ",hidden={},parts={},connections={}}
	loading=true
	refresh()
	status("Đang tải "..entry.title)
	local desc
	local ok,err=pcall(function()
		desc=buildLook(p,entry)
		if entry.restoreEntry then p.entry,p.savedKey=entry.restoreEntry,entry.restoreKey end
		if not desc or stale() then return end
		p.resolved=desc:Clone()
		local needsPreview=false
		for _,item in ipairs(p.items) do
			if item.kind=="Animations" or item.kind:match("Animation$") or item.kind:match("Makeup$") then needsPreview=true break end
		end
		p.canFit=not needsPreview and not shop.visualOnly
		if shop.visualOnly then p.native=false end
		if p.canFit then
			p.stage="Mặc trực tiếp"
			if shop.tryAvatar(p,desc,stale) then return end
		end
		p.stage=shop.hasBody(desc) and "Kiểm tra dáng R15" or "Tạo trang phục"
		p.model=shop.buildRig(desc,stale,p.rigType)
		if stale() then return end
		shop.applyStyle(p.model,p.source,p.items)
		p.stage="Hiển thị"
		if shop.preparePortrait and panel.Visible then shop.preparePortrait(p) end
		if p.native and collectClassic(p) then
			p.model:Destroy()
			p.model=nil
		else
			p.native=false
			local actor=char:FindFirstChildOfClass("Humanoid")
			p.localBody=p.canFit and actor and actor.AddAccessory~=nil
			if not p.localBody then prepare(p) end
		end
	end)
	if p.working then p.working:Destroy() p.working=nil end
	if stale() then
		dispose(p)
		if token==wearID then loading=false refresh() end
		return
	end
	loading=false
	if not ok then
		dispose(p)
		shop.syncWheel()
		refresh()
		issue(p.stage,err)
		return
	end
	if not desc then
		dispose(p)
		if clearPreview()~=false then status("Đã tháo món cuối cùng.") end
		return
	end
	if not p.applied and shop.applied then
		loading=true
		local restored=shop.restoreAvatar()
		loading=false
		if not restored or stale() then dispose(p) refresh() return end
	end
	local last
	if preview and not entry.transient then
		last=snapshot(preview,"previous",preview.entry.title)
		last.restoreEntry,last.restoreKey=preview.entry,preview.savedKey
		last.transient=true
	end
	-- Only commit a live fit once all parts have been installed.
	if p.localBody then
		local previous=preview
		local fitted=previous and previous.fit
		local dressed=previous and previous.clothing
		if dressed then shop.releaseClassic(previous) end
		if fitted then shop.releaseFit(previous) end
		local okFit,success=pcall(shop.fitOnCharacter,p)
		if okFit and success then
			p.native=true
			p.rig="Local"
			if p.skipped>0 then p.rig=p.rig..(glass.english and " · Skipped " or " · Bỏ qua ")..p.skipped end
		else
			-- Undo any partial mesh or accessory changes before preparing the same rig.
			shop.releaseFit(p)
			p.localBody=false
			local ready,reason=pcall(prepare,p)
			if not ready or stale() then
				dispose(p)
				if last then last.base:Destroy() end
				if dressed and preview==previous and not stale() then dressClassic(previous) end
				if fitted and preview==previous and not stale() then
					local restored,done=pcall(shop.fitOnCharacter,previous)
					if not restored or not done then dispose(previous) preview=nil end
				end
				if not stale() then
					refresh()
					issue(p.stage,reason)
				end
				return
			end
		end
	end
	dispose(preview)
	preview=nil
	local applied,why=true,nil
	if not p.applied and not p.fit then applied,why=pcall(p.native and dressClassic or bind,p) end
	if not applied then
		if last then
			shop.pushLook(shop.past,last)
		end
		dispose(p)
		refresh()
		issue(p.stage,why)
		return
	end
	if last then
		shop.pushLook(shop.past,last)
	end
	if not entry.transient then shop.emptyLooks(shop.future) end
	preview=p
	shop.syncWheel()
	if (entry.userId or entry.account or entry.directOutfit) and not entry.snapshot then
		entry=table.clone(entry)
		entry.snapshot=p.base:Clone()
		p.entry=entry
		p.source=entry
	end
	if (entry.userId or entry.account or entry.directOutfit) and pinned[entry.id] then pinned[entry.id]=entry end
	if not entry.transient and (not entry.kind or shop.active(entry,p)) then
		for i,old in ipairs(history) do
			if old.id==entry.id then table.remove(history,i) break end
		end
		table.insert(history,1,entry)
		if #history>60 then table.remove(history) end
	end
	if tab=="picks" and shelf==4 then shop.collection() else refresh() end
	detail=p.rig.." · "..entry.title.."\n"..(p.native and "Hiển thị trực tiếp trên nhân vật gốc."
		or (p.partial and "Một số khớp dùng dáng gốc." or p.dynamic and "Đã đồng bộ dáng." or "Thiếu khớp chuẩn. Hiển thị dáng tĩnh."))
	if p.present then detail=detail.." · Ánh sáng trong game"
	elseif p.fallback then detail=detail.." · Viewport 3D ("..p.fallback..")" end
	glass.say(log,detail)
	local action=entry.baseSlot and "Đã tháo" or entry.userId and "Đã sao chép" or (shop.active(entry,p) and "Đã mặc" or "Đã tháo")
	if p.current and p.errors[p.current] then
		status(p.current=="Emote" and "Không tải được Emote · Thử động tác khác" or "Chưa phát được động tác · Giữ dáng gốc",true)
		return
	end
	if p.emote then action="Thử emote khi đứng yên" end
	if entry.kind=="HeadPack" and shop.active(entry,p) then
		status("Đã đổi đầu · Chọn Bộ skin để đổi thân")
		return
	end
	local suffix=((not p.native and (forceStatic or not p.dynamic)) and " · Dáng tĩnh" or "")..(p.fallback and " · Viewport" or "")
	if p.skipped and p.skipped>0 then
		status((glass.english and "Missing accessories · " or "Thiếu phụ kiện · ")..p.skipped,true)
	else status(action.." · "..entry.title..suffix) end
end
shop.wear=wear
wearButton.Activated:Connect(function()
	if selected.kind=="EmoteAnimation" then
		if forceStatic then status(glass.english and "Disable still pose" or "Tắt dáng tĩnh",true) return end
	end
	wear(selected)
end)
-- Keep naming separate from sharing. A saved card is only published after the
-- file service has returned the exact bytes that were written.
function shop.storeLook(look)
	if not shop.disk then return false end
	local valid,test=pcall(function()
		return shop.decode(shop.encode(look),look.title,shop.nextSave+1)
	end)
	if not valid then return false end
	test.base:Destroy()
	look.number=look.number or shop.nextSave+1
	pinned[look.id]=look
	if not shop.persist() then
		pinned[look.id]=nil
		return false
	end
	shop.nextSave=math.max(shop.nextSave,look.number)
	shelf=2
	show("picks")
	selectEntry(look)
	return true
end
saveSet.Activated:Connect(function()
	if preview and not loading and shop.disk and saveSet.Visible then shop.nameOutfit() end
end)
static.Activated:Connect(function()
	forceStatic=not forceStatic
	highlight(static,forceStatic)
	glass.say(static,forceStatic and "Dáng tĩnh" or "Dáng tự động")
	status(forceStatic and "Giữ dáng đứng để chụp ảnh." or "Tự chọn dáng theo nhân vật.")
end)
glass.say(static,"Dáng tự động")
function shop.collection()
	if tab~="picks" then return end
	local list=featured
	glass.say(empty,"Chưa có mẫu nào.")
	if shelf==2 then
		list={}
		for _,e in pairs(pinned) do list[#list+1]=e end
		table.sort(list,function(a,b)
			if (a.number or 0)~=(b.number or 0) then return (a.number or 0)>(b.number or 0) end
			return a.title<b.title
		end)
		glass.say(empty,"Lưu bộ đầu tiên từ Catalog.")
	elseif shelf==4 then
		list={}
		list=shop.inventory()
		glass.say(empty,"Chọn một món trong Catalog để bắt đầu phối đồ.")
		if #list>0 then selected=list[1] end
	elseif shelf==3 then
		list=history
		glass.say(empty,"Những bộ đã mặc thử sẽ xuất hiện tại đây.")
	end
	if #list>0 and not table.find(list,selected) then selected=list[1] end
	render(list,true)
end
-- Browse the contents without replacing the catalog cursor or its scroll offset.
do
	local function components(entry)
		local list,ids={},{}
		local function append(kind,id,name)
			local spec=shop.types[kind]
			if not spec or not id or ids[id] then return end
			ids[id]=true
			list[#list+1]={assetId=id,kind=kind,id="asset:"..id,component=true,
				title=spec[2].." · "..(name or entry.title)}
		end
		if entry.kind=="Animations" then
			local fields=shop.bundleFields(entry)
			for _,s in ipairs(shop.states) do
				local key=s[1].."Animation"
				append(key,fields[key])
			end
		else
			local function read(rows)
				for _,v in ipairs(rows or {}) do
					if (v.Type or v.type)~="UserOutfit" then
						append(shop.assetType(v.AssetType or v.AssetTypeId or v.assetType),v.Id or v.id,v.Name or v.name)
					end
				end
			end
			read(entry.bundled)
			if #list==0 then
				local details=game:GetService("AvatarEditorService"):GetItemDetailsAsync(
					entry.bundleId or entry.id,Enum.AvatarItemType.Bundle)
				read(details.BundledItems or details.bundledItems)
			end
		end
		return list
	end
	shop.splitButton.Activated:Connect(function()
		if closing or tab~="catalog" or loading then return end
		if shop.split then
			local previous=shop.split
			shop.split=nil
			selected=previous.entry
			render(results,true)
			grid.CanvasPosition=Vector2.new(0,previous.scroll)
			draw()
			status("Đã trở lại Catalog.")
			return
		end
		if selected.assetId then shop.recommend() return end
		local from,token=selected,request
		if not from.bundleId and type(from.id)~="number" then return end
		status("Đang đọc các món trong bộ…")
		local ok,list=pcall(components,from)
		if closing or token~=request or selected~=from or tab~="catalog" or shop.split then return end
		if not ok then issue("Tách bộ",list) return end
		if #list==0 then status("Roblox chưa trả về các món có thể thử riêng.",true) return end
		shop.split={entry=from,scroll=grid.CanvasPosition.Y}
		selected=list[1]
		render(list,true)
		status(#list.." món · Chọn từng món để phối")
	end)
end

local function markFilters()
	local library=tab=="picks"
	local target=library and shop.savedGrid or shop.searchGrid
	if target~=grid then
		grid.Visible=false
		target.Visible=false
		grid=target
		shop.canvasHeight=nil
		shop.tick.Visible=false
		shop.tick.Parent=grid
		for _,card in ipairs(cards) do
			card.button.Visible=false
			card.button.Parent=grid
		end
	end
	shop.browsing.Visible=not library
	shop.library.Visible=library
	strip.Visible=tab=="catalog"
	gridH=shop.gridHeight-(strip.Visible and 42 or 0)
	place(grid,0,strip.Visible and 88 or 46,shop.width,gridH)
	for i,b in ipairs(shop.buttons) do highlight(b,shop.group==i) end
	for i,b in pairs(shop.quick) do shop.segment(b,shop.group==i) end
	shop.seek(shop.categoryGlass,tab=="catalog" and shop.quick[shop.group],true)
	shop.seek(shop.shelfGlass,tab=="picks" and shelves[shelf],true)
	highlight(shop.off,shop.includeOff)
	highlight(shop.localOnly,shop.offlineMode)
	glass.say(shop.off,"Đồ ngừng bán")
	glass.say(shop.localOnly,"Kho dự phòng")
	local current=shop.groups[shop.group][1]
	local sortName=shop.offlineMode and "Có sẵn" or (shop.group==1 and "Bộ lọc" or current)
	if (utf8.len(glass.translate(sortName)) or 0)>11 then sortName="Đã lọc" end
	glass.say(shop.sortTitle,sortName)
	shop.sortTitle.TextSize=(utf8.len(glass.translate(sortName)) or 0)>8 and 11 or 13
	for i,b in ipairs(filters) do highlight(b,i==category) end
	for i,b in ipairs(shelves) do
		b.Visible=tab=="picks"
		shop.segment(b,i==shelf)
	end
end
local function addRows(rows,direct,destination,existing)
	local results,seen=destination or results,existing or seen
	for _,item in ipairs(rows) do
		local id=tonumber(item.Id or item.id or item.OutfitId or item.outfitId)
		local price=tonumber(item.Price or item.price or item.LowestPrice or item.lowestPrice)
		local priceStatus=item.PriceStatus or item.priceStatus
		if priceStatus=="Free" then price=0 end
		local product=tostring(item.ItemType or item.itemType or ""):match("([%w]+)$")
		if (not product or product=="Outfit" or product=="UserOutfit") and tonumber(item.OutfitId or item.outfitId) then
			id=tonumber(item.OutfitId or item.outfitId)
			product="Outfit"
		end
		local raw=item.BundleType or item.bundleType
		local body=shop.bundleTypes[tonumber(tostring(raw))] or tostring(raw):match("([%w]+)$")
		if body=="AvatarAnimations" then body="Animations" end
		local kind=shop.assetType(item.AssetType or item.AssetTypeId or item.assetType or item.assetTypeId)
		local parts=item.BundledItems or item.bundledItems or item.Items
		local e
		local unavailable=priceStatus=="Off Sale" or priceStatus=="OffSale"
		local allowed=direct or ((not unavailable or shop.includeOff)
			and (shop.group~=32 or price==0))
		if id and id>0 and allowed then
			if product=="Bundle" then
				if body=="BodyParts" or body=="DynamicHeadAvatar" then
					e={id=id,bundled=parts}
					for _,v in ipairs(parts or {}) do
						if (v.Type or v.type)=="UserOutfit" then e.outfit=e.outfit or v.Id or v.id end
					end
				elseif body=="Shoes" or body=="Animations" or body=="DynamicHead" then
					e={id=body:lower()..":"..id,kind=body=="DynamicHead" and "HeadPack" or body,
						bundleId=id,bundled=parts}
				end
			elseif product=="Outfit" or product=="UserOutfit" then
				e={id="outfit:"..id,outfit=id,directOutfit=true}
			elseif product=="Asset" and kind and shop.types[kind] then
				e={id="asset:"..id,assetId=id,kind=kind}
			end
		end
		if shop.group==19 and not direct and e and e.kind~="EmoteAnimation" then e=nil end
		if e and not seen[e.id] then
			if e.bundled then
				-- Drop unused nested metadata before retaining long catalog feeds.
				local compact={}
				for _,v in ipairs(e.bundled) do
					local code=v.AssetType or v.assetType or v.AssetTypeId
					if code and (v.Type or v.type)~="UserOutfit" then
						compact[#compact+1]={Id=v.Id or v.id,AssetType=code,Name=v.Name or v.name}
					end
				end
				e.bundled=compact
			end
			seen[e.id]=true
			e.title=item.Name or item.name or tostring(id)
			e.price=price
			e.offSale=unavailable
			results[#results+1]=e
		end
	end
end
function shop.direct(word)
	return word:match("^user:%d+$") or word:match("^@[%w_]+$") or word:match("^%d+$") or word:match("^outfit:%d+$")
		or word:match("^bundle:%d+$") or word:match("^asset:%d+$")
		or word:match("roblox%.com/catalog/%d+") or word:match("roblox%.com/bundles/%d+")
		or word:match("roblox%.com/users/%d+") or word:match("roblox%.com/outfits/%d+")
end
function shop.lookup(word)
	if not shop.direct(word) then return nil end
	local user=word:match("^@([%w_]+)$")
	local account=tonumber(word:match("^user:(%d+)$") or word:match("roblox%.com/users/(%d+)"))
	if user then account=Players:GetUserIdFromNameAsync(user) end
	if account then
		return {entry={id="account:"..account,account=account,title=user and "@"..user or "Avatar #"..account}}
	end
	local outfit=tonumber(word:match("^outfit:(%d+)$") or word:match("roblox%.com/outfits/(%d+)"))
	if outfit then
		return {entry={id="outfit:"..outfit,outfit=outfit,directOutfit=true,title="Bộ #"..outfit}}
	end
	local bundle=word:match("^bundle:(%d+)$") or word:match("roblox%.com/bundles/(%d+)")
	local id=tonumber(bundle or word:match("roblox%.com/catalog/(%d+)") or word:match("(%d+)$"))
	local editor=game:GetService("AvatarEditorService")
	local function details(kind)
		local row=editor:GetItemDetailsAsync(id,Enum.AvatarItemType[kind])
		assert(row,"Không tìm thấy ID")
		return row
	end
	if not bundle and word:match("^%d+$") then
		local ok,row=pcall(details,"Asset")
		if ok and shop.types[shop.assetType(row.AssetType or row.AssetTypeId)] then return row end
		return details("Bundle")
	end
	return details(bundle and "Bundle" or "Asset")
end
-- Recommendations are a temporary sub-list. Preserve the search cursor and
-- scroll offset so returning to a long list never re-requests earlier pages.
function shop.recommend()
	menu.Visible=false
	if tab~="catalog" or closing then return end
	if shop.split then status("Bấm Trở lại trước khi tìm gợi ý khác.") return end
	local entry,token=selected,request
	if not (entry.assetId or entry.bundleId or type(entry.id)=="number") then
		status("Chọn một món hoặc một bộ từ Catalog trước.",true)
		return
	end
	local list,known={},{[entry.id]=true}
	status("Đang tìm món tương tự…")
	local ok,err=pcall(function()
		local api=game:GetService("AvatarEditorService")
		local rows={}
		if entry.assetId then
			for _,v in ipairs(api:GetRecommendedAssetsAsync(Enum.AvatarAssetType[entry.kind],entry.assetId)) do
				local item,product=v.Item or v,v.Product or {}
				rows[#rows+1]={ItemType="Asset",Id=item.AssetId or item.Id,Name=item.Name,
					AssetType=item.AssetType or item.AssetTypeId or entry.kind,
					Price=product.IsFree and 0 or item.Price or product.PriceInRobux,
					PriceStatus=product.IsForSale==false and "OffSale" or nil}
			end
		else
			for _,v in ipairs(api:GetRecommendedBundlesAsync(entry.bundleId or entry.id)) do
				local product=v.Product or {}
				rows[#rows+1]={ItemType="Bundle",Id=v.Id,Name=v.Name,BundleType=v.BundleType,
					BundledItems=v.Items,Price=product.PriceInRobux,
					PriceStatus=product.IsForSale==false and "OffSale" or nil}
			end
		end
		addRows(rows,false,list,known)
	end)
	if token~=request or closing or selected~=entry or tab~="catalog" or shop.split then return end
	if not ok then issue("Gợi ý",err) return end
	if #list==0 then status("Roblox chưa gợi ý thêm cho món này.") return end
	shop.split={entry=entry,scroll=grid.CanvasPosition.Y}
	selected=list[1]
	render(list,true)
	status(#list.." gợi ý từ Roblox")
end
glass.tap(shop.related,shop.recommend)
-- Compact public metadata only. Decode bundle members only on the requested
-- page. Meshes, clothes and animations still come from Roblox.
shop.index=[==[
b2|48|300|0|0|51:892268340,55:892267099,53:892265784,52:892267917,50:892267521,48:892269341,54:892268710,0:132923214|Elder Animation Package
b1|51|500|0|0|29:880480242,28:880480905,30:880481515,31:880482189,27:880483171,8:880484135,0:132923217|Dragon Lord
b2|55|750|0|0|51:837024662,55:837023892,53:837023444,52:837024350,50:837024147,48:837025325,54:837025054,0:132923221|Pirate Animation Package
b2|56|300|0|0|51:837011741,55:837010234,53:837009922,52:837011171,50:837010685,48:837013990,54:837012509,0:131830024|Cartoony Animation Package
b1|57|5000|0|0|29:835773716,28:835774674,30:835775204,31:835775885,27:835776319,41:835777026,0:132923222|Ten Million Robux Man
b2|63|300|1313056|17757|51:754637456,55:754636298,53:754635032,52:754637084,50:754636589,48:754639239,54:754638471,0:131830026|Mage Animation Package
b2|68|500|0|0|51:734327140,55:734326330,53:734325948,52:734326930,50:734326679,48:734329002,54:734327363,0:131830028|Knight Animation Package
b1|69|300|0|0|19:718245473,8:718247234,29:718248682,28:718249147,30:718249642,31:718250119,27:718250893,0:132923231|TechnoWizard
b1|71|175|0|0|29:717372780,28:717373536,30:717373888,31:717374452,27:717375183,41:717372448,0:132923233|Wild Starr
b1|72|1000|0|0|29:689353667,28:689354372,30:689354916,31:689355509,27:689356325,8:689357409,0:131830029|BattleBot 5000
b2|75|750|0|0|51:658832408,55:658831143,53:658830056,52:658832070,50:658831500,48:658833139,54:658832807,0:131830031|Ninja Animation Package
b1|76|500|0|0|8:658806514,19:658805662,29:658809058,28:658810188,30:658810644,31:658812155,27:658817436,0:132923237|Flame Guard General
b2|79|1000|0|0|51:619542203,55:619544080,53:619543231,52:619542888,50:619541867,48:619541458,54:619543721,0:131830032|Levitation Animation Pack
b1|192|17000|0|0|29:139607570,28:139607625,30:139607673,31:139607718,27:139607770,8:139610147,0:131929437|Korblox Deathspeaker
b1|345|800|0|0|29:2506420330,30:2506421603,28:2506422651,31:2506424038,27:2506424984,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,8:2510396714,0:320978073,0:6116264866944350,78:107336847577883,79:126671480788251|Wanted Desperado
b1|301|600|0|0|28:30255487,29:30255524,30:30255545,31:30255578,27:30255460,0:131929566|The Katana Kid
b1|302|700|0|0|27:29413338,28:29413371,29:29413410,30:29413442,31:29413476,0:131929567|Thane of the Fen
b1|303|350|0|0|27:28675908,28:28675922,29:28675959,30:28675988,31:28676017,0:131929568|Magnabot
b1|304|175|0|0|27:28279160,28:28279217,29:28279859,30:28279894,31:28279938,0:131929569|CoolKid McAwesome
b1|305|300|0|0|27:28269799,28:28269842,29:28269868,30:28269916,31:28269977,0:131929570|Spaceman
b1|306|400|0|0|27:27847359,28:27847382,29:27847412,30:27847445,31:27847473,0:131929571|Pirate Swashbuckler
b1|307|175|0|0|27:27493604,28:27493629,29:27493648,30:27493683,31:27493718,0:131929572|Tentacled Alien
b1|308|175|0|0|28:27402580,27:27402546,29:27402641,30:27402714,31:27402742,0:131929573|Action Figure
b1|309|175|0|0|27:27132957,28:27132990,29:27133013,30:27133040,31:27133055,0:131929574|Bear Suit
b1|310|500|0|0|27:27121265,28:27121306,29:27121353,30:27121393,31:27121432,0:131929575|Mr. Roboto
b1|316|1000|0|0|29:2261885812,28:2261889458,30:2261890704,31:2261891808,27:2261892873,8:2261884342,19:2261881814,0:146986147|Typhinius the Gatekeeper
b1|346|800|0|0|29:2506459261,30:2506461105,28:2506463313,31:2506464601,27:2506465366,41:2506468806,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320983117,0:5304952744488215,78:109717995785296,79:99017371897019|Barb the Barbarian
b1|347|1200|0|0|29:2506713855,30:2506715959,28:2506717119,31:2506718673,27:2506719786,8:2506723543,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320988137,0:6632711630734912,79:77947704881762,78:76936371685147|Knight of Splintered Skies Ascendant
b1|348|800|0|0|29:2506728252,30:2506729378,28:2506730315,31:2506731576,27:2506732473,8:2506735110,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320993170,0:6446869382142607,79:126926134325800,78:103894103475256|Warhound Class B-1
b1|349|500|0|0|29:2506784220,30:2506785182,28:2506785952,31:2506786432,27:2506787021,8:2506789240,42:2506790618,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320998366,0:6619310116206977,79:129052570783840,78:135074637659858|Police Officer Nash
b1|350|600|0|0|29:2510127833,30:2510128993,28:2510130307,31:2510131428,27:2510132307,8:2510126544,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321004138,0:5294118021698874,78:75928620283636,79:139615700952753|Dark Age Apprentice
b1|351|500|0|0|41:2510145007,29:2510146251,30:2510148119,28:2510151347,31:2510152853,27:2510154576,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321009988,0:5958560083262669,79:98496735172243,78:86149892743797|Dr. Lauren, Artifact Excavator
b1|352|550|0|0|29:2510235573,30:2510237468,28:2510239052,31:2510240753,27:2510241887,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321311535,0:5993752915273081,79:73793301149551,78:114110315314206|Bionic Ninja
b1|353|250|0|0|29:2510260686,30:2510269155,28:2510270282,31:2510271496,27:2510272577,41:2510274573,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321308434,79:15057840947,0:23452394585,78:91105009347610|Skelly
b1|354|500|0|0|29:2510291447,30:2510293337,28:2510294914,31:2510296479,27:2510297717,8:2510302180,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321306241,0:4596844383957995,78:96883328123117,79:100717938835635|Knight of Chivalry
b1|355|500|0|0|29:2510316699,30:2510321585,28:2510323057,31:2510325715,27:2510327563,41:2510334624,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321300926,0:5448044366907072,78:106029353246709,79:92820783002396|Elf Guardian of the Northern Border
b4|299652|0|178255|19732|79:15938951781,78:15938951885,0:25696513671|Silly Fun
b1|126|0|5928300|17757|11:301809996,12:301811279,41:301819845,43:301820684,29:301824684,28:301825492,30:301825699,31:301825891,27:301826032,0:131830047,0:18087730441,78:14532855772,79:14532846222|John
b4|949|0|361760|19230|79:10725826963,78:10725833199,76:10725837187,0:11166682528|Man Face
a67|7192553841|0|499243|18841||Zip Hoodie - Black
a68|9240757332|0|306959|19082||Knit Sweater - Black
a66|6984763785|0|344061|18799||Casual Sweats - Black
a41|1103003368|0|2400665|17452||Orange Beanie with Black Hair
a8|417457461|0|830836|16942||ROBLOX 'R' Baseball Cap
a41|2956239660|0|2775544|17968||Belle Of Belfast Long Red Hair
a61|3360689775|0|1830698|18071||Salute
b3|872|0|394386|19067|70:7193165925,71:7193166879,0:3340373818072266|Roblox Sneakers - Gray
a41|451221329|0|2490362|16990||True Blue Hair
b1|130|0|1606177|17757|11:301806786,12:301810423,41:301818464,42:301820310,29:301822804,28:301822975,30:301823492,31:301823806,27:301824116,0:131929365,79:12930215322,78:12930193545,0:23452353640|Lin
a8|607702162|0|1030823|17176||Roblox Baseball Cap
a61|5915779043|0|1091368|18570||Applaud
a42|376527500|0|632473|16862||Orange Shades
b1|589|0|2583287|18212|29:4381815211,30:4381817635,28:4381819685,31:4381821661,27:4381823417,8:4381828509,46:4381832739,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:1704895554,79:12724232885,78:10647852134,0:23452511817|Junkbot
a43|18112476810|0|147701|19892||User Ads Backstage Pass
b1|605|0|793861|18288|29:4637116155,30:4637242166,28:4637242874,27:4637244207,41:4637254498,11:4637596615,12:4637601297,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,31:4637243648,0:2219390889,79:11822635053,78:11822637523,76:11822640407,0:23452532337|Dennis
a43|18112503797|0|227043|19892||Living Art: User Ads
a66|9120251003|0|250842|19067||Wetsuit Pants - Black
b4|968|0|136033|19283|79:11308945948,78:11308935548,76:11308949065,0:11685920016|Check It
a61|3360692915|0|1359904|18071||Tilt
b1|338|0|2220632|17821|29:2493559059,30:2493559856,27:2493586650,8:2493590711,31:2493776828,28:2493786076,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320912307,0:6657648211601613,79:137831860413813,78:93547411709462|Knights of Redcliff: Paladin
b1|125|0|2402081|17757|11:301810204,12:301811432,41:301819935,42:301820724,29:301824684,28:301825492,30:301825699,31:301825891,27:301826032,0:131830046,0:18087730441,79:14532846222,78:14532855772|Oakley
b3|896|0|215224|19109|70:9482987287,71:9482991343,0:3360714190049562|Sneakers - White
a43|376527115|0|854011|16862||Jade Necklace with Shell Pendant
b1|282|0|557653|17757|27:48474356,41:48474294,0:131929545|ROBLOX Girl
b1|127|0|1110124|17757|11:301809497,12:301811027,41:301819154,42:301820642,29:301824684,28:301825492,30:301825699,31:301825891,27:301826032,0:131830048,0:18087730441,79:14532846222,78:14532855772|Casey
b4|948|0|361171|19230|79:10725626210,78:10725638029,76:10725634831,0:11166516435|Woman Face
a8|2646473721|0|493836|17878||Roblox Visor
a8|607700713|0|465241|17176||Roblox Logo Visor
a8|1772336109|0|553106|17665||Down to Earth Hair
a8|48474313|0|333710|15056||Red Roblox Cap
a8|617605556|0|790738|17184||Medieval Hood of Mystery
a8|4819740796|0|930427|18346||Robox
a8|3403874988|0|221117|18079||The Encierro Cap
a8|97391349903076|0|16206|20795||Podori Mascot Head
a42|376526673|0|1643733|16862||Stylish Aviators
a44|119934643965525|0|1209680|20607||Starwisp
a8|4047554959|0|102798|18173||International Fedora - Brazil
a8|3438342658|0|87662|18085||International Fedora - Argentina
a8|3992084515|0|64586|18166||International Fedora - Vietnam
a8|4324158403|0|29174|18207||International Fedora - Japan
a8|3033910400|0|63604|17990||International Fedora - Germany
a8|4094878701|0|77019|18179||International Fedora - Mexico
a8|3662265036|0|52360|18123||International Fedora - Indonesia
a8|4489239608|0|38189|18235||International Fedora - United Kingdom
a8|4391384843|0|68889|18216||International Fedora - Russia
a8|3443038622|0|51758|18086||International Fedora - Peru
a8|3033908130|0|78627|17990||International Fedora - France
a8|4246228452|0|30979|18198||International Fedora - Spain
a8|3499972183|0|39458|18096||International Fedora - Colombia
a8|3940375351|0|63046|18159||International Fedora - Philippines
a61|89598007624288|55|45293|20759||Balenci - Shoot
a61|104131847054135|55|449811|20518||Jamal Brazil Groove
a61|106708015414624|55|380560|20406||Endless Aura Floating
b2|2623795|300|3027020|20245|51:126354114956642,55:106810508343012,53:124765145869332,52:115715495289805,50:93993406355955,48:123695349157584,54:106537993816942,0:3839701361087310|adidas Community Animation Pack
a61|87668650071869|55|14598|20756||headbop edit [OG]
b2|222841386035460|300|141831|20773|51:119746358129482,55:100111337369366,53:80582666965985,52:101553124918760,50:100284631246078,48:91302282894680,54:73932254515337,0:5266879510242481|Cyberpsycho Glitch Pack
a61|88522952970107|55|24566|20755||Needy Roll Wave Dance
b2|356|0|1413738|17827|51:2510235063,55:2510242378,53:2510238627,52:2510236649,50:2510233257,48:2510230574,54:2510240941,0:327051961|Rthro Animation Package
a61|79017619155911|55|146425|20504||Wall Phase (GLITCH)
a61|76361248833307|55|314088|20389||Godly Aura fly pose idle
b2|118197814212593|300|30842|20722|51:83722924052224,55:78358136553727,53:89671418002934,52:121746049115978,50:95160187466407,48:137813014236039,54:133326424619130,0:6501521929012534|Vibing Animation Pack
a61|78563142672686|55|12188|20756||Toc Toc Midas Dance
a61|126680028271116|55|52305|20544||low cortisol pookie bear
a61|140700426367366|55|15694|20742||Christmas Winter Ice Skating
b2|43226236383957|300|134709|20683|51:110604733161954,55:105983703270796,53:132565671235504,52:75211096170063,50:88582791671646,48:134283157573581,54:72620812593886,0:6129476183113542|Cute Wave Animation Pack
a61|96908245529644|55|71649|20663||🔥 I got that feeling 🔥
a61|132384701706046|55|258283|20308||💀MM2 Fake Dead
a61|129137631307251|55|26956|20766||Angry Bunny Stomp
a61|80157425764591|55|15423|20711||Paris Bop
a61|125834937067780|55|15253|20774||Needy V sit Split Drop
a61|95325218641213|55|281426|20606||Psycho Teddy
a61|75300958972158|55|34569|20727||ʚ ︵ adorable princess sitting pose
a61|127949204568787|55|9698|20684||peaceful balance
a61|110348711077449|55|75025|20371||Invisible
a61|87891628617367|55|78208|20715||ReDreaming Angel - Angels of Delusion Dance ZZZ
a61|71302743123422|55|254789|20307||Popular
a61|96840108562842|55|32006|20749||You’re Under Arrest - ILLIT (Part 1 Chorus)
a66|7192664790|0|222577|18841||Casual Sweats - Gray
a72|9240776381|0|214200|19082||Long Ruffle Skirt - White
a66|6984740059|0|180028|18799||Cargo Pants - Brown
a65|9240752338|0|315743|19082||Tie-Front Top - White
a67|7192549218|0|164899|18841||Leather Jacket - Black
b3|894|0|125379|19109|70:9481782649,71:9481786623,0:3632950290010607|Canvas Shoes - White
a67|8516620262|0|79936|19003||Hooded Jacket - Gray
a67|8648380153|0|232113|19018||Trench Coat - White
a64|7178736794|0|227455|18839||Roblox T-Shirt - Black
a68|6984769289|0|160445|18799||Knit Sweater - Beige
a66|7192681239|0|87273|18841||Textured Leather Pants - White
a64|9112474888|0|79668|19067||Basic T-Shirt - Gray
a69|7192685245|0|46608|18841||Floral Swim Trunks - Blue
a64|9120031517|0|139026|19067||Baseball Long Sleeve - B&W
a67|8516609675|0|148028|19003||Denim Jacket - Light Wash
a67|8648389231|0|132048|19018||Zip Hoodie - Teal
a69|9174391966|0|147535|19074||Bermuda Shorts - Black
a67|8516612751|0|102821|19003||Denim Jacket - White
a64|7178737816|0|72550|18839||Roblox T-Shirt - White
b3|905|0|55977|19110|70:9483690316,71:9483697460,0:579611300949289|Canvas Shoes - Gray
a68|9240758221|0|68602|19082||Knit Sweater - Gray
a66|8721985925|0|57902|19026||Motorcycle Pants - Brown
a64|7178740556|0|137455|18839||Baseball Long Sleeve - Red
a69|9274635732|0|27050|19085||Floral Swim Trunks - White
a2|1260428|0|41514|13859||Guitar Hero 2 Logo
a2|1487756|0|32150|13945||hong kong
a2|1351714|0|61507|13898||blinggg
a2|1376925|0|147176|13908||penguin hoodie
a2|1447844|0|26536|13933||i like pie
a2|1377799|0|27930|13908||Film Negative Feather of Future Indians
a2|1683887|0|49612|13980||LOL Wut
a2|1755962|0|28309|13988||c
a2|1719488|0|73479|13984||Scatman Johns Vest
a2|1771625|0|7597|13989||#
a2|1755956|0|16426|13988||b
a2|1633019|0|8272|13974||You can have it for free
a2|1751311|0|25503|13988||Crystal Skeleton
a2|1627363|0|33534|13974||wool hood So cute X3 FREEEE!
a2|1649722|0|48518|13976||Black/Yellow Smiley!
a2|1679984|0|8762|13980||scribblesmiley
a2|1639361|0|19762|13975||Cyber Suit30
a2|1000003|0|35631|13580||Smiley Flower
a2|1431511|0|15465|13928||ninja shirt
a2|1036727|0|75349|13682||Erik Is My Hero
a2|1662730|0|14166|13977||Carl1
a2|1422429|0|3870|13925||random picture
a2|1653633|0|7888|13976||Verified shirt
a2|1739292|0|13032|13986||pizza shirt*transparent*+free
a2|1403497|0|7009|13918||Seahawks Jersey.jpg
a2|17578965036|0|36587|19865||The Classic VIP
a2|1639359|0|5573|13975||Cyber Suit31
a2|1683028|0|10099|13980||Mummy Shirt
a2|1736470|0|2834|13986||Link
a2|1736473|0|7265|13986||wolf link!
a2|1323373|0|4834|13885||black shirt of pawnage
a2|1573748|0|16386|13966||O RLY? Shirt
a2|1546452|0|12205|13960||ROBLOX Band Fan shirt (FREE)
a2|1563394|0|7918|13963||Staff Shirt (Telamon)
a2|1362114|0|5327|13902||Sparta_Sign_by_discipleofmalice.jpg
a2|1465716|0|3201|13939||Happy Lemon
a2|1499270|0|3883|13947||Bomber Jacket
a2|1649596|0|5508|13976||who ever bot this shirt thank you
a2|1705783|0|11454|13982||Halloween Tails
a2|1575242|0|3518|13966||Space
a2|1643723|0|4538|13975||Its tainsparent
a2|1625499|0|5249|13974||magnetic atmosfhere
a2|1650495|0|7295|13976||black and red
a2|1475939|0|16316|13942||Noob shirt
a2|1659666|0|3940|13977||super ultra donation
a2|1740230|0|653|13986||supersquierl
a2|1591061|0|32283|13969||Cute Wolf
a2|1609662|0|2406|13972||W.W.EMPLOYEE(WINCORP WORLD)
a2|1730878|0|4968|13985||FFA Club Shirt 2
a2|1673019|0|5734|13979||#######
a2|1731625|0|5197|13985||bluesteel shirt
a2|1683388|0|7029|13980||Sonic
a2|1778656|0|4672|13990||[ Content Deleted ]
a2|1639518|0|4796|13975||Cyber #####
a2|1662637|0|3870|13977||#######
a2|1589365|0|4208|13969||350 z
a2|1779994|0|4679|13990||[ Content Deleted ]
a2|1567847|0|3366|13964||######## #### #######
a2|1364366|0|2340|13903||fancy pants character
a2|1633333|0|5094|13974||Toasty!
a2|1600528|0|4202|13971||Mariostrikers Uniform
a2|1419145|0|4813|13925||tristan11s shirt of ownage
a2|1603782|0|5968|13971||"OMG PURPLE" Admin Badge - N.T.
a2|1799396|0|2676|13992||Custom Shirt For FriendKing
a2|1417069|0|3119|13924||ELECTRIC GUITAR
a2|1662700|0|1245|13977||#####
a2|1498448|0|2270|13947||my 2nd signiture shirt
a2|1445674|0|915|13932||##### #######
a2|1299460|0|4052|13876||Element Logo (Transparent)!
a2|1485056|0|12663|13944||Dark Super Sonic
a2|1700186|0|4738|13982||do the dew!
a2|1773005|0|1616|13989||TrophyStand AdminShirt
a2|1389282|0|2008|13912||Me with dragon shirt
a2|1747324|0|3328|13987||silver the hedgehog
a2|1639327|0|5646|13975||Cyber Suit35
a2|1603736|0|5759|13971||"Stone" Admin Badge - No Transparency
a2|1789607|0|1927|13991||screw
a2|1575552|0|1120|13966||Garry Studio's ROCKS/Fan Shirt*FREE*
a2|1582417|0|1741|13967||Objection de arimasu
a2|1740755|0|4124|13986||Get a suit
a2|1639424|0|8225|13975||Cyber Suit20
a2|1671240|0|1489|13978||Herooftime101 Trading Card
a2|1491622|0|1534|13946||sheild.jpg
a2|1731317|0|1476|13985||FFA Club Shirt
a2|1605324|0|2063|13971||Untitledfg-1
a2|1634387|0|3426|13974||its good to eat ramen
a2|1719595|0|4826|13984||C00L27 Trading Cards:Keith
a2|23939248|0|3008|14684||Mr. Piggy
a2|1720755|0|3775|13984||IMAG0023
a2|1621982|0|12840|13973||Yellow Dragon of the Western Winds
a11|607785314|0|2619744|17176||ROBLOX Jacket
a11|3670737444|0|686078|18124||Roblox Shirt - Simple Pattern
a11|144076358|0|3234613|16097||Blue and Black Motorcycle Shirt
a11|398633584|0|2091974|16905||Denim Jacket with White Hoodie
a11|382538059|0|655439|16875||Green Jersey
a11|398635081|0|596271|16905||Blue Plaid Shirt
a11|398634295|0|674563|16905||Pastel Starburst Top with Gray Jacket
a11|4047886060|0|82670|18173||Purple and Teal Top
a11|4047884939|0|259698|18173||My Favorite Pizza Shirt
a11|4047884046|0|97348|18173||Guitar Tee with Black Jacket
a11|144076436|0|1567785|16097||Grey Striped Shirt with Denim Jacket
a11|382537702|0|541962|16875||Teal Shirt
a11|382538295|0|495260|16875||Guitar Tee with Black Jacket
a11|382537085|0|506270|16875||I <3 Pizza Shirt
a11|78689422308727|5|135078|20170||Zompe ☠️
a11|116020896530022|5|1946|20417||Christmas
a11|6148885088|5|12019|18623||Christmas
a11|17828041045|5|31828|19886||glorp alien cat
a11|74526050770162|5|1935|20441||Christmas
a11|114341248|5|29120|15824||black
a11|98948415124436|5|151099|20226||vkei
a11|121290662034472|5|100392|20087||Pinstripe Mafia Woman Vest Suit [+]
a11|12142438478|5|92282|19370||suit
a11|123193711263166|5|75402|20204||vkei
a11|117636588721572|5|5863|20031||Christmas
a11|90007798526113|5|41352|20123||Supreme x Umbro Track Jacket
a11|124604403583635|5|143366|20129||black white polka dot lace corset sleeves y2k grey
a11|90787762613314|5|9479|20511||McDonalds [+]
a11|129483850477831|5|33338|20321||Boxing
a11|97568866159741|5|5327|20581||Baddie
a11|73955472607528|5|10793|20305||spiderman
a11|13505652810|5|41431|19498||Pink Bape
a11|121052388840520|5|42709|20244||vkei
a11|118039569988230|5|15478|20030||christmas
a11|13707005008|5|33237|19518||tech fleece
a11|71456654300961|5|71588|19966||Black cute
a11|16962629976|5|18824|19813||Suit
a11|84535421752991|7|27912|20259||Baju putih polos kece
a11|123939454789155|5|15107|20231||Alpinestars
a11|13112718134|5|67215|19460||階層
a11|110836283969137|5|5380|20583||Evade
a11|8565346973|5|42316|19009||🤍 Maid Dress
a11|11112380477|7|33239|19264||emo punk realistic sweater
a11|91935913277701|5|16610|20186||vkei
a11|12499718918|5|51260|19403||Crimson Red Shirt + Black Jacket
a11|14650490740|7|31847|19601||Saitama (Pajamas) (+)
a11|87960799387133|5|5466|20318||moe
a11|18835449648|5|14391|19941||Y2k
a11|4488962626|5|10408|18235||Christmas Santa 🎄
a11|9580459045|5|101800|19120||Emo
a11|12056153845|5|107559|19362||red y2k
a11|8151831221|5|3654|18962||Christmas
a11|17013631047|5|83060|19817||yabujin
a11|14509680733|5|19452|19589||ChromeHearts Long Sleeve
a11|79477522770221|10|17758|19983||White Sweater
a11|18956574409|7|40676|19950||affliction (+)
a11|15657011134|5|1194|19708||Midas
a11|129802039941402|7|21825|20205||Monster [+]
a11|8852871235|5|37367|19040||dark tribal cross zip
a11|74397866309739|5|27654|20292||Light pink
a11|15630817253|16|72948|19705||white baggy long sleeve tee matching set (m)
a11|86210949347519|1|42898|20074||fluffy striped winter hood (tan ver) onesie
a11|82966150195733|5|52217|20103||Black Tank Top
a11|137732463728326|5|6266|20137||I <3 RIVALS T-Shirt
a11|15827963687|8|45438|19723||deftones
a11|131115293535335|5|37763|20377||Blue Stripe Shirt with Neck Tie (kalcer style)
a11|75616138850894|5|80811|20193||Igari
a11|137296265324812|5|5177|20521||Arenabot Top
a11|12827520515|5|35587|19434||pusheen
a11|8346103048|5|68876|18985||(AG) black overall w stripped shirt
a11|104391054092017|5|3052|20681||Hoodie AC Milan Kaka
a11|18274001828|7|59012|19904||pj shirt cat white black
a11|74707712629633|5|31260|20076||Denim Tears
a11|135923649521077|5|2271|20524||REAL MADRID
a11|114902860011363|5|16435|20216||♰ vkei
a11|129425755774013|5|45102|20276||vkei
a11|12254851653|7|120834|19381||My Little Pony ✨🦄
a11|123939037835229|5|5388|20533||BRASIL
a11|100251058781132|5|94645|19994||Coquette
a11|11896243862|5|16522|19349||Spiderman +
a11|137243772675056|5|10357|20548||emo vamp stylish cute top
a11|128218806099462|7|3848|20305||black tank top
a11|12690748725|6|7931|19421||white
a11|15544181341|5|691|19695||Santa
a11|11788073556|5|9366|19336||Christmas !!
a11|140071016806524|5|23802|20212||vkei
a11|10752453625|7|112464|19233||grey and black striped sweater with rips
a11|14170222665|5|92696|19561||cyber y2k vamp emo white long sleeve
a11|9105941469|7|34438|19066||domo
a11|82562481345785|5|3457|20583||ILLIT Iroha It's Me Outfit
a12|398633812|0|2087712|16905||Black Jeans with White Shoes
a12|398635338|0|1110537|16905||Ripped Skater Pants
a12|398634487|0|2338088|16905||Beautiful You Jeans
a12|144076760|0|2941882|16097||Dark Green Jeans
a12|382538503|0|424080|16875||Black Jeans with Sneakers
a12|382537950|0|289453|16875||Jean Shorts with White Shoes
a12|382537569|0|372272|16875||Black Jeans
a12|382537806|0|762030|16875||Jean Shorts
a12|88270342307378|5|52462|20212||vkei
a12|16368919769|5|117256|19767||true religion
a12|74824141494444|5|6963|20540||blush
a12|91321960147976|5|66751|20278||black pant
a12|10546832797|5|125284|19214||Heart Boxers
a12|100035890346155|5|27735|20340||vkei
a12|16092670534|5|94297|19746||black and white pajamas
a12|122830636856404|7|17773|20027||christmas
a12|74827642361405|5|84509|20209||vkei
a12|15901064855|5|76404|19729||black grunge dark y2k dh emo boy punk evade
a12|6007998297|5|5031|18593||Christmas
a12|4495391912|5|34013|18237||Christmas
a12|13548452231|5|75770|19502||black hello kitty [-]
a12|91151766440767|5|17909|20294||Black
a12|8565793393|5|80464|19009||🐾 Cat Girl Maid outfit dress [-]
a12|130827151216492|5|883|20409||CHRISTMAS ### ######### ### ######### ###
a12|78744557958332|5|76870|20032||ugg shorts
a12|8448024653|20|1771|18996||blue H
a12|7235690794|5|64418|18849||socks
a12|117436666145142|5|53733|20007||White pants
a12|13063157758|5|35299|19456||Jogging Pants
a12|71085196321861|5|798|20746||black white rockstar
a12|16534673975|5|19001|19779||Y2K Retro Brown
a12|72540935611469|5|37035|20287||vkei
a12|114233303398328|10|53103|20344||denim skirt trendy tights warm winter boots
a12|7085619259|5|105766|18820||y2k ok swag yay emo cyber grunge vamp aesthetic
a12|131442680393622|5|24107|20314||Terno [-]
a12|14782027873|5|135928|19615||Brown Fur Barbie Outdoor Winter Ushanka Russian
a12|12598481285|5|158881|19412||cargo pants grey black star
a12|11796311175|5|4263|19337||Christmas ❄
a12|12719043468|5|40496|19424||Black
a12|18167714254|7|57096|19897||Evade
a12|15439791458|5|133775|19684||y2k white star da hood jeans outfit vkei
a12|100619899265606|5|38700|20416||Blush
a12|134545647601155|5|4160|20399||Christmas
a12|7581780596|10|180644|18897||vamp emo cyber y2k streetwear grim rock evade vkei
a12|14876830197|7|111309|19624||Mandraka baddie moe emo y2k
a12|93431349455278|5|6258|20305||Spiderman
a12|95982046269422|5|48675|20434||y2k denim shorts da hood 2000s leg warmers
a12|11164834217|5|72574|19269||winter white leg warmers core xmas santa preppy
a12|84282842939806|5|14755|20316||moe
a12|110992506541382|5|45506|20276||moe
a12|122127482236986|5|25250|20252||y2k Stylish Jeans
a12|107228894253691|5|1801|20431||🎅 🦌 🎄 Christmas 🎅 🦌 🎄
a12|14712307968|5|128080|19608||twilight
a12|15439306507|5|178542|19684||spiderman red fit da hood vkei
a12|5706164157|5|31492|18523||Black Shorts
a12|18270430948|7|81786|19904||fall
a12|115241092364153|5|68481|20219||panda-moe
a12|13853180785|5|14395|19532||red
a12|16086841833|5|31651|19745||blushy knees
a12|121430187355487|5|70742|20004||igari ♡
a12|14650507350|7|27161|19601||Saitama (Pajamas) (-)
a12|72348963370854|5|5547|20554||Stylish black pants Y2K
a12|99417565893310|5|94916|20403||igari
a12|109868391000764|5|17452|20192||troll
a12|99039943059733|5|891|20451||Christmas
a12|129512336852435|5|5770|20521||Arenabot Bottom
a12|82494012294976|5|7450|19990||云彩tights
a12|18105944281|5|150277|19892||cutecore black bow leg warmers skirt emo goth y2k
a12|13776596066|5|7617|19525||white
a12|114591761733949|5|20557|20335||Shorts Black Socks
a12|116066388451807|5|55187|20010||Forest Witch Black Gothic Dress
a12|121322491543545|5|87651|20142||cute pink
a12|17594411926|5|7250|19867||adidas Black Stripe Tracksuit Pants
a12|95011091467628|5|10592|20532||School Skirt
a12|11716488680|5|15177|19328||Christmas #### #####
a12|78057194470944|5|25781|20087||igary shoujo coquette mori kei dollete softy y2k
a12|106053917732585|5|637|20531||hello kitty
a12|18449892780|5|68330|19916||affliction ★
a12|89752559532073|5|4438|20191||vkei
a12|15074051700|5|41627|19645||caution tape halloween
a12|12698624409|5|68028|19421||ฅ^•ﻌ•^ฅ Kawaii Cat Black Overalls
a12|111615104190591|5|3671|20518||Takis
a12|85115451600281|5|257|20427||Natal
a12|18449311995|5|8931|19916||Denim Tears
a12|128796389643673|5|2232|20583||୨୧ polka dot
a12|18613538415|7|37629|19927||smirched
a12|78716090908217|5|462|20580||Femme Soule [-]
a12|86133395917126|5|107590|20265||Mori kei matching outfit grow a garden (red)
a12|13747635677|5|20937|19522||cutecore 🐇 🍼 🐾
a12|98533176984990|5|5024|20477||moe
a72|78748562746347|65|9151|20767||Y2K Fur Corset Dress w/ Leg Warmers (Red)
a72|123656290162097|65|1013|20768||Snow Ruffle Skirt w/ Socks & Fur Boots (Red)
a72|72164664040980|65|20979|20616||Grunge Ruffle Skirt w/ Fur Boots Outfit (Black)
a72|92529435057921|120|5991|20766||Cute Fluffy Bunny Onesie w/ Slippers (Pink)
a72|104354982948850|65|57541|20390||🍀Black Ruffle Skirt w Snow Fur Boots
a72|124699781630053|115|1222|20781||MOG - Nana Gajah
a72|109728976938775|120|799|20782||Keju_chicken hoodie
a72|98624490299137|65|3870|20684||Goth Skirt
a72|93141958221653|65|353|20758||Diva Distressed Denim Shorts Grey
a72|72684200382975|120|3685|20434||Woman Christmas Outfit - Red
a72|80697438634783|120|9859|20273||Sheikh Outfit White Kandura Thawb Traditional Arab
a72|136108652738399|65|997|20057||Red Velvet Christmas Skirt w/ Snowflakes
a72|120578835612720|120|5099|20359||♡ : cute ruffled lolita dress in pink
a72|127794231182174|120|2141|20766||Cute Fluffy Bunny Onesie w/ Slippers (Black)
a72|117513292124772|65|5361|20616||Grunge Ruffle Skirt w/ Fur Boots Outfit (Gray)
a72|82621643784655|65|9498|20521||Cute White Ruffle Dress
a72|127189992022768|120|1697|20361||Christmas
a72|70627510333603|120|2034|20766||Cute Fluffy Bunny Onesie w/ Slippers (Light Blue)
a72|119911794993363|65|6713|20632||White Ruffle Skirt Snow Boots Mini Chic Y2K Outfit
a72|102197094624203|120|2970|20409||Christmas
a72|92143850641387|170|1023|20772||Christmas
a72|17343003426|65|47547|19843||Chibi Doll Mini Skirt
a72|137872658986156|120|313|20787||Keju_Pop Art Pink
a72|115889508876424|170|359|20783||Christmas
a72|129958166809082|65|1374|20755||Chic Off Shoulder Puff Sleeve Dress (Dark Red)
a72|90077475886421|60|6770|20563||Cute Layered Pink Doll Cat Skirt Outfit
a72|93184339134629|120|8237|20528||♥Y2K Strap Top & Lowrise sweat pants set AllBlack♥
a72|75838836746766|65|4036|20532||Skirt White Velvet Bows Layered Ruffle Mini Chic
a72|102484115248618|120|1232|20767||Cute Christmas Dress in Red
a72|121670349090248|65|1157|20753||Coquette Knit Skirt w/ Leg Warmers (Cream)
a72|108008619072139|65|1227|20667||Y2K Bow Tiered Ruffle Mini Skirt (Brown)
a72|100848827615798|75|2367|20644||Relaxed Baggy Streetwear Outfit (White Brown)
a72|78232915382132|65|13041|20390||🍀Black Denim Skirt w Snow Fur Boots
a72|116085390670362|65|19938|20390||🍀White Ruffle Skirt w Snow Fur Boots
a72|89872257725735|65|4331|20548||Skirt Black Chic Layered Ruffle Mini Short Y2K
a72|133004248908918|65|2442|20755||Chic Off Shoulder Puff Sleeve Dress (Dark Brown)
a72|85026218352053|120|12366|20404||Christmas Teddy Elf Outfit
a72|84523852430851|120|1513|20766||Cute Fluffy Bunny Onesie w/ Slippers (Lavender)
a72|116550066609621|60|8966|20461||Cute White Ruffled Valentines Angel Dress
a72|129031729251903|65|18556|20388||Skirt Black Fur Chic Layered Ruffle Mini Short Y2K
a72|137767728330069|60|626|20726||Cute Fluffy Christmas Santa Dress in Red
a72|70883233515457|65|905|20715||3.0 Pink Cute Ruffled Babydoll Dress Angel Doll
a72|129569382294674|65|1371|20719||3.0 White Polka Dot Cute Ruffled Doll Angel Dress
a72|125780009047814|65|744|20758||Black Y2K Goth Denim Shorts w/ Fur Boots Outfit
a72|71773546173350|65|1446|20700||Denim Mini Skirt Blue Jean Y2K Chibi Chic Ribbons
a72|87329049543286|120|352|20774||Velvet Ruffle Christmas Dress w/ Cape (Red)
a72|115050492016861|120|1485|20651||Christmas Coquette GingerBread Dress
a72|110664388730428|120|1502|20766||Cute Fluffy Bunny Onesie w/ Slippers (White)
a72|136879345016683|65|547|20715||3.0 Red Cute Ruffled Babydoll Dress Angel Doll
a72|113721458388519|120|15835|20612||Kawaii Pastel Outfit
a72|82749333236492|120|3581|20566||Jew Outfit
a72|93340818784732|120|1169|20660||Brown One Strap Denim Overall Outfit
a72|138716903003645|65|1025|20605||Skirt White Chic Layered Ruffle Mini Short Y2K
a72|104982678489677|65|10471|20283||Gothic Layered Ruffle Mini Skirt with Belt
a72|129567668719660|65|2047|20632||Red Ruffle Skirt Snow Boots Mini Chic Y2K Outfit
a72|84622959570157|65|4506|20533||Skirt White Velvet Bows Layered Ruffle Mini Chic
a72|109550247955015|65|1294|20621||Red Silk Balloon Skirt Chic Layered Ruffle Y2K
a72|80140060587797|85|975|20756||Stole Christmas
a72|120850644430025|140|1464|20066||Red pleated christmas dress
a72|81737824781656|170|1736|20754||Christmas
a72|113386268243514|65|411|20605||Skirt Black Chic Layered Ruffle Mini Short Y2K
a72|104159541108475|120|643|20705||Braided Cutout Polo Dress (Black)
a72|79910993904016|65|2604|20605||Skirt Black Silk Chic Layered Ruffle Mini Y2K
a72|73855722366869|65|3007|20699||3.0 Pink Cute Ruffled Doll Dress Angel Babydoll
a72|77645155961021|65|8327|20390||🍀Y2K Denim Skirt w Snow Fur Boots
a72|138310744978792|65|1613|20676||Black Ruffle Skirt Emo Grunge Boots Y2K Outfit
a72|121711590069504|65|4125|20616||Petite Grunge Ruffle Skirt w/ Fur Boots (Brown)
a72|117977832238170|120|30846|20111||Black & White Classic Anime Cat Maid Dress
a72|90074680919494|60|1635|20709||୨ৎ cute flowy dress w ribbon in white & pink
a72|88488830156942|65|2751|20533||Skirt Pink Pastel Velvet Bows Layered Ruffle Mini
a72|119564416866992|60|6452|20551||Cute Black Ruffled Doll Dress with Bow
a72|105817380216083|120|6235|20028||Santa Dress red white
a72|97812823282316|125|1306|20742||Softly BodySet
a72|94544536972000|65|1875|20595||🖤 Black Ruffle Mini Skirt
a72|140295689500098|65|1397|20700||Y2K Coquette Ruffle Skirt w/ Leg Warmers (Pink)
a72|127898726443911|65|637|20755||✧♡✧ Red Velvet Draped Christmas Skirt
a72|120664308155944|65|21|20792||ORNA / Tile Black Bunny Ruffle Skirt Y2K UGC
a72|110112889499186|115|3532|20400||Saudi Sheikh Kandura Thawb Traditional Arab
a72|121953354138672|65|1417|20722||3.0 Black Cute Ruffled Doll Angel Valentines Dress
a72|85130784041815|65|1609|20559||Black Jirai Kei Ruffle Skirt
a72|133653040919281|65|2824|20548||Skirt White Chic Layered Ruffle Mini Short Y2K
a72|116532129745560|65|311|20700||Denim Mini Skirt Black Jean Y2K Chibi Chic Ribbons
a72|112947324126685|60|5420|20551||Cute White Ruffled Babydoll Dress with Bow
a72|15908872263|65|40021|19729||Y2K ☆ Denim miniskirt ☆
a72|70980163170271|65|1571|20676||Cute Igari Mori Kei Apple Dress with Purse
a72|130085982427551|65|735|20602||Coquette Lace Up Ruffle Skirt (Beige)
a72|89965678610270|65|2642|20632||Black Ruffle Skirt Snow Boots Mini Chic Y2K Outfit
a72|71727491583107|115|1655|20601||Spiderman
a72|137431794707631|120|2685|20574||Maid Dress Black White Classic Anime Ruffle Ribbon
a8|3409612660|0|63278|18080||International Fedora - USA
a8|3822880197|0|74539|18145||International Fedora - Ukraine
a8|3398308134|0|44637|18078||International Fedora - Canada
a8|4584042059|0|25622|18269||International Fedora - Netherlands
a8|3656493304|0|53811|18122||International Fedora - South Korea
a8|4381707497|0|48125|18214||International Fedora - Turkey
a8|4154538250|0|35023|18187||International Fedora - Chile
a8|4645404679|0|31267|18292||International Fedora - Thailand
a8|4645400486|0|23180|18292||International Fedora - Australia
a8|4622081834|0|20737|18283||International Fedora - China
a8|4584029953|0|34942|18269||International Fedora - Poland
a8|73806172412277|0|676153|20265||Roblox Learn Plumera Crown
a43|107016726530712|0|517407|20265||Roblox Learn Heart Necklace
a8|72173440970233|95|28433|20383||Christmas Hat Red Santa Holiday New Year Natal 🎅
a44|150381051|300|774986|16150||Spring Fairy
a8|123481796514068|0|653|20764||Black Buckle Beret Y2k
a44|80860190568906|55|4088|20763||Christmas Boy Avatar
a8|113968382529920|95|5145|20416||Christmas
a8|123725951778786|95|8927|20369||Christmas
a8|75908917097690|95|27681|20032||Comfy Dark Red Christmas Santa Hat
a8|117021544168081|95|8720|20732||christmas hat with bow ♡
a45|16290585600|95|355066|19761||Earbuds
a45|86404483074277|55|10378|20430||V2.0 Christmas Lights (Colored)
a8|136500056621582|0|692|20764||Brown Ushanka
a43|113936189730604|55|7172|20600||Black Tactical Neck Gaiter Face Mask
a43|70628516537542|55|4256|20740||Christmas
a45|97956435042472|55|46590|20528||earbuds + ipod bunii
a44|113259026648744|55|11439|20664||Boy Avatar Shoulder
a45|3756389957|55|500268|18137||Cursed Flames
a47|93448468211775|65|9159|20637||absorbent matching blue
a43|83104465831644|55|873|20614||R6 1.0 Goth Girl Femme Soule Collar
a42|118308788444510|0|750|20764||Cute Cookie Bite
a8|119153912220117|95|31789|20032||Comfy Pink Christmas Santa Hat
a8|18419951631|95|90898|19914||Silver Star Iconic Sigil Crown
a44|74450601740888|55|15730|20665||Oldschool Animation Pack Shoulder
a8|77916990743574|95|1466|20713||Christmas
a8|75460469697445|95|27987|20032||Comfy Black Christmas Santa Hat
a8|109543446057602|95|34732|20578||Brown Leather Beret Hat (Gold)
a43|109351405808922|55|1157|20772||[BEST] Cartoony GTA 6 Chain
a8|140127383196216|95|79636|20022||[⏳] Black Steel Horns Of Conquest
a8|86503301869769|95|1692|20388||Christmas
a8|133714364120100|0|745|20764||White Headphones
a44|120966019616410|55|76621|20554||[ANIMATED] Devil ↔ Angel Cats Monochrome
a8|82367619524356|95|18121|20542||propeller hat
a8|105463441277923|95|3489|20383||Christmas Hat Black Santa Holiday New Year Natal
a46|87647534737736|60|483|20614||[Back] R6 1.0 Goth Girl Femme Soule Dress
a8|15415706666|95|19460|19681||Green Elf Hat
a44|109145656473443|55|292|20740||Elf Left Shoulder Pal 1.0
a45|140217304136945|55|57511|20728||🦌 Christmas Reindeer
a8|90253021418108|95|5224|20741||Christmas Reindeer Antlers Headband
a42|98844129420490|90|2173|20579||Femme Soule
a8|79310010000699|0|283|20764||Y2k Buckle Beret (Brown)
a8|76003554273804|0|101|20789||The Armoured 24K Helmet
a44|108194583344331|55|95925|19970||Luffy Gear 5 Aura Haki
a8|99660741162664|95|11627|20400||Christmas Hat
a44|115633829152935|55|5637|20723||Black Cat on Shoulder
a8|105268898990071|95|135281|20318||grunge distressed cat cap
a8|16728048088|95|159480|19795||Light Brown Ushanka
a8|129278995181160|95|4146|20416||Christmas Hat Dark Red Santa New Year Natal 🎅
a43|129055253489985|55|19851|20125||cross chain
a8|85855887479909|95|3168|20353||Christmas
a47|129654807973329|65|70635|20144||Holdable Dual Karambit - Darkheart Black Void
a8|13184975791|95|256077|19466||Grey Flame Shades Raised
a44|116905687424394|0|102|20794||Retro Arcade Shoulder Pal
a46|114079040409436|0|23|20798||Phone and Tablet Aura
a8|90842937370582|95|57564|20398||♡ ꒰ kawaii black low droopy cat ears
a42|70671047184136|95|30892|20370||Deal With It Meme Pixel Sunglasses
a8|123661047819012|95|6655|20595||LA Fitted Hat
a44|91869215484913|55|471|20720||Galaxy
a8|83389659801057|95|6892|20417||Brown Fur Fluffy Winter Earmuffs
a43|89728916471078|55|68923|19995||Black Plaid Scarf
a8|84013554885494|0|5433|20764||Blue Winter Beanie
a42|86314641248471|95|27240|20463||anime glasses
a42|136457733167605|95|11161|20463||Black Shades
a8|113256557818875|95|395|20401||Christmas Santa Hat
a47|90151514169216|65|2780|20390||Black Hanging Y2K Waist Suspender 1.0
a8|133636726420597|65|2690|20649||White Anime Cartoony Hair
a43|104446747191536|55|69090|20045||3.0 Plaid Scarf Brown Snow Cozy Striped Knit Warm
a8|134980470062677|95|27375|20394||Black and White Crown
a44|77947662255350|55|51912|20671||Boy Avatar Bundle Shoulder
a8|102085951637372|95|22004|20510||Cat Ears
a8|100467838297249|95|8382|20047||Christmas
a47|18670125985|65|54635|19930||Elite Suspender Waist Straps V3 Silver
a43|95759058631463|55|12201|20077||Christmas Cape
a43|96943282159690|55|18770|20410||gold 67 chain necklace
a44|81309247621911|55|1100|20382||Christmas
a8|139985855730835|95|48831|20204||Cartoony Crown
a8|91370944326188|95|24678|20470||Y2K Black Winter Fur Hood in Black
a8|83054621625071|95|2661|20053||✅ Christmas Tree Valkyrie
a43|97014221222474|55|10790|20475||White Knit Sweater Kawaii Cozy Kitty Winter Cape
a8|74582153158320|95|49625|20505||Brown Beret w Lace and Bows
a43|124442197389942|55|19685|20330||Black Headphones Neck
a44|92403094377615|55|22511|20702||Mai Sakurajima Anime Girl Hug
a8|17225320544|95|351119|19833||Black Goth Captain Hat
a8|87171347485123|90|1178|20754||Cuffem
a8|118262682568415|95|9634|20003||Santa Hat 🎅
a44|108585254211944|55|8251|20748||[Animated] Weirdcore Following Eyes Aura
a8|109241534086849|95|5569|20384||Christmas
a46|106406491552016|140|330|20615||Goth Girl Femme Soule Tail
a8|80789589957740|95|5294|20718||Ethereal Christmas Fairy Fawn Antlers w/ Jewels
a8|71473734763099|95|6716|20398||Reindeer with Red Bow
a44|72816324505849|55|5137|20519||Black Scythe Shoulder
a43|18236318644|55|61968|19901||Gold Clover Necklace 3.0
a8|71333612696191|95|23387|20462||♡ ꒰ Cute Fawn Fluff Hood in Light Brown
a8|6598332297|95|26142|18718||Black Ruffle Hat
a43|134509324925691|55|5045|20356||autism chain necklace
a8|125892049886895|95|60002|20432||Backwards Black Cap
a8|83960657335506|95|54401|20385||Worn Black Beanie
a8|116800588219346|95|3902|20417||Chunky White Fur Fluffy Winter Earmuffs
a42|86580378204047|90|96147|20427||۶ৎ kawaii doll 3d eyes with lashes
a46|117365011204593|60|1306|20638||Femme Soule Torso
a8|115945884642261|95|8110|20578||Black Fabric Beret Hat (Silver)
a8|127776237107794|95|25589|20509||larp cap
a8|140718144511195|95|24329|20376||Earrings
a43|71781751654902|55|5790|20027||Christmas 🎄
a8|116930991247014|95|32343|20296||Black Gothic Void Rusty Halo Crown
a42|77114547635728|90|6717|20075||Christmas Noob Face 4
a42|93164909887339|55|74752|20137||8-bit fish snack V2
a8|118035446358036|95|17690|20590||[ANIMATED] Angelic Crown
a43|88237536437296|55|703|20688||🎃 BEST Neck for Headless 🔪
a44|92103900635619|55|3213|20399||Christmas
a47|89049420839334|140|299|20789||Femme Soule Tail / Goddess Reflux
a8|121565918852171|95|5416|20353||Santa
a45|96943582076652|55|18487|20419||silly big belly christmas winter snowman suit
a42|133664564599541|0|75|20796||Official Desir’s Analysis Spell Circle
a44|105741656781433|55|3771|20649||Pink Love Aura Cupid Wings
a45|111865883962618|65|6436|20765||┊♰ ꒱ cozy off shoulder winter dress 3.0 ꒰plaid꒱
a44|74136002256053|55|23322|20334||i heart my gf girlfriend text
a42|73764714382181|95|14868|20102||Y2K Star Chain Trendy Low Thin Siren Nerd Glasses
a45|135553105897768|55|7410|20703||Pink Scarf 3.0
a47|87470074178066|140|12926|20446||♡ baby fawn tail bambi deer choco brown
a8|72977335693807|95|9750|20389||Cute Winter Beanie Hat White
a42|112601868499057|95|28563|20461||♡ ⋮ Cute Kawaii Emo Nerdy Mustache
a43|102479973401382|55|33309|20110||Black Hoodie
a43|131878261935376|55|14219|20073||cute kawaii christmas kitty black scarf
a8|87688255908247|90|1861|20768||Fred slime
a8|81216039026936|95|1308|20727||Doom's Head [Dark Eyes]
a44|77762950612663|55|1397|20664||Cartoony Rainbow Crown Neck Fur Dragon Aura Combo
a8|10527433092|95|168105|19212||Mama Kiwi
a8|80729225440249|95|52302|20460||Pot Pan Hat
a46|97606430674586|900000|1097|20791||Frozen Moon Sword
a43|84591356552726|55|9393|20616||gothic vamp choker & silver layered necklaces 3.0
a47|97751191098023|65|3087|20653||Black Goth Grunge White Skull Chained Rope Belt
a8|73456731323836|95|30350|20172||⭐ Polka Dot Headband - Black/White
a8|106180737044721|900000|1013|20798||Eclipsed Star Crown
a44|94338100520653|55|416|20690||Merry Christmas Text
a8|17627081584|95|165981|19869||Black Buckle Belt Beret Cap
a47|104596972505864|65|14719|20385||Gojo Katana
a8|85925973351261|95|77106|20317||cute black kitty ears filter
a8|11666241096|65|28862|19322||Downfall Cowlick [Silver White]
a8|111838079775622|95|22101|20324||👻Y2K Emo White Alice Fitted Hat👻
a42|136417103367439|95|6843|20509||black round rectangular tear drop glasses
a47|84629336575689|65|5300|20522||RIVALS Keyrambit
a42|78989566349825|95|90773|20330||black mustache
a8|106012774319975|90|24362|20575||Static Wolf Head
a8|95788662271415|95|341|20607||Femme Soule Ears
a8|77630589626314|95|65338|20566||⏳ Rainbow Animated Blue Neon + Stars
a44|103198957648025|55|76017|20463||wings and heart aura (pink)
a45|131740907052260|55|19073|20404||Star Wand
a45|117586346317406|60|12400|20717||cozy cute winter fluffy deer fawn flowy dress
a8|99970283455041|95|38121|20031||Kawaii Deer Ears Brown With bow
a8|80008924771949|95|695|20735||Christmas Cowboy Hat
a47|18154390923|65|59603|19896||Elite Suspender Waist Straps
a45|120049173600243|60|38628|20392||pretty black princess dress
a8|126935320145101|95|740|20416||cute plaid christmas cat ears in white
a8|140094373109538|95|33494|20734||Goat Mask
a46|192557913|1000|562315|16420||Sparkling Angel Wings
a42|99390056782510|95|2278|20347||Christmas
a8|118871368952031|95|31726|20274||baby pastel pink heart tiara
a8|139152472|95|938859|16059||Holiday Crown
a61|136699203665480|55|8901|20652||fighting
a61|82922583245072|55|13518|20771||Low Cortisol Pookie Bear
a61|93125740098409|55|29838|20766||Hmph Trend
a61|107822111841444|55|34280|20752||Pop - ILLIT
a61|104142334418357|55|251039|20307||[BEST] It's Gangnam Style!
a61|84610542731166|55|9966|20777||Huss Huss Huss Dance Ody
b2|57393899235237|300|147860|20654|51:138791542100078,55:98178584535094,53:120880326870608,52:140709061221147,50:98791635084597,48:132683235998205,54:133193009842625,0:6018161978876713|👼 Angel (Floating)
b2|122746952391276|300|224522|20637|51:87378581612013,55:134893286312907,53:114496981964667,52:78753669029804,50:78668034869322,48:114544880037945,54:77472834006636,0:5647581018157832|Cute Kawaii
a61|70919402339484|55|204205|20567||Scuba Nick Wilde
a61|109355510139052|55|8143|20644||🤣 SCUBA
b2|111293482078246|300|16046|20708|51:92979925036969,55:121991851630650,53:131180413715531,52:92684641308924,50:116737021859282,48:88812736819289,54:95949707663366,0:6465861506456611|R6
a61|82882753823435|55|20747|20757||Keep Dancing 🔥
a61|134549066534305|55|6278|20770||Bounce sassy
b2|4294795|300|691484|20439|51:73137983344853,55:75183215343859,53:123973978164540,52:129527230938281,50:99457463463495,48:140398319728398,54:119007025452432,0:1993983209845480|adidas aura animation pack
b2|75516916017735|300|25855|20691|51:113302425395863,55:115623601914778,53:126634667691085,52:118460296684272,50:85667877022507,48:117164743830822,54:85093588341738,0:6263246616475406|Zombie Animation Pack
b2|4899847411546|300|207271|20627|51:75638427965557,55:131290152729043,53:77610456891399,52:74451563346167,50:74203422263286,48:116293937663140,54:110044773049875,0:4868087836991319|Endless Aura Floating Pack
b2|110171525191894|300|53378|20704|51:74674784968304,55:133128146559758,53:127260927842532,52:130274488108762,50:115374885927822,48:140355616705328,54:96197208133150,0:4553276395400915|Cute Kawaii Shy Bouncy Chibi
b2|211040081182180|300|49065|20707|51:78183721668320,55:118460778792477,53:92063337157472,52:131413728351657,50:86578079037041,48:98643530987165,54:130983280832971,0:6394944037635203|꒰ Cute Kawaii Doll Anime Girl Pack
a61|109942383036823|55|24915|20600||💕 Hug
a61|120904242187887|55|189970|20562||🤣 GOOFY FLAP FLY ANIME - FUNNY MEME
b2|11538438424436|300|40261|20749|51:99387492322287,55:96668730060111,53:87958459715797,52:90348684874438,50:115448742289675,48:133693211721131,54:137429619170103,0:4993718803134343|Korblox Community Animation Pack
a61|76975360527314|55|8100|20717||Jamal Brazil Groove
a61|91671584660717|55|54561|20670||I got that feeling
a61|99268575331928|55|5908|20770||neck roller
a61|72947568152049|55|103989|20446||Cute Sit
a61|90060828560018|55|20724|20727||Sayo Lang Dance
a61|114943261868976|86|23529|20566||baddie shake
b2|151819968930057|300|205494|20637|51:103718214826066,55:116254697237169,53:123079125703048,52:91133124065771,50:74672131231886,48:72034200995655,54:121980654863805,0:5710687803374693|Victoria Model
a61|98603994713783|55|240669|20308||Rat Dance
b2|43|300|3025433|17757|51:973771666,55:973767371,53:973766674,52:973770652,50:973768058,48:973773170,54:973772659,0:132923209|Toy Animation Pack
b2|115540548213210|300|220862|20630|51:121468276202179,55:83096586914276,53:71971990553119,52:86777047181866,50:83063007119941,48:73563861115457,54:71637541197973,0:5477821334017412|Jolly Animation Pack
a61|125783279336153|55|80929|20525||WISH NLE
a61|118853736905967|55|106492|20401||Wall Aura Farm Pose
a61|121499003751453|79|39767|20597||🍰Cheer You Up
a61|110276251507187|55|28777|20579||Godly Aura Pose
a61|138431313591911|55|59354|20441||Zombie Run
b2|151114451428303|300|60626|20722|51:126128555792560,55:73059465908509,53:135447357477083,52:92091987589604,50:110696013433154,48:93481574935124,54:99540157339077,0:6516155120511200|R6 Cute Bouncy Shy Swaying
a61|94735585000460|55|24203|20638||FLAPPY BIRDY FLY
a61|127764273000599|55|129079|20315||Dropkick
a61|133685484220846|55|88782|20422||KATSEYE - GNARLY
a61|93450937830334|55|36722|20310||Billy Bounce
b2|141911125952142|300|4809|20748|51:74073615757767,55:110755441206786,53:81895456932762,52:72340219762372,50:73440781291995,48:83426883050344,54:103980440873768,0:5137678174728691|Aura Animation Pack
b2|667|300|5614430|18453|51:5319922112,55:5319909330,53:5319900634,52:5319917561,50:5319914476,48:5319931619,54:5319927054,0:3095466070|Oldschool Animation Pack
b2|254632800573246|300|32664|20700|51:73989458214808,55:92930058986667,53:101026325251832,52:91252889953188,50:132303258335826,48:108889451290135,54:74308699327957,0:5654826514212157|Flying Aura Animation Pack
a61|136188611265380|55|32409|20765||Angry Cute Tsundere 😡
a61|135513377448640|55|9011|20593||🎉Mii Cheering🎉
a61|132600795042399|55|3527|20719||Bby Wow trend
a61|97712836759707|55|39333|20338||Happy Cat
a61|91442631640229|55|22005|20663||La Salsa Dance
a61|101573394483995|55|409169|20312||Effortless Aura Pose
a61|115203580644128|55|174816|20376||⚡ Raiden Punching Armstrong
a61|126497397360168|55|24566|20554||I WANNA RUN AWAY
a61|136866906454533|55|4056|20772||Worm Movement
a61|86661605617738|55|1993|20779||Midas Dance Toc Toc
a61|124573621747512|55|26334|20425||Take The L Emote
a61|105248382902194|55|144861|20314||Party Rock Anthem
a61|83215289068456|55|8120|20656||IShowSpeed Bounce
b2|81397985471047|300|171845|20631|51:112758171987743,55:105398643971664,53:81980688988481,52:95845383984913,50:91206221270256,48:77455242814172,54:137674505873151,0:6659582853767721|Cute Bouncy
b2|30057108863841|300|18585|20706|51:76313576842804,55:111142612694357,53:103016147312701,52:103614270376699,50:72701781400782,48:76384439515135,54:99359550134879,0:5427357216182255|Ninja Animation Package
b2|196406588490702|300|47070|20673|51:119892349337465,55:107449839532520,53:104584436783768,52:87268353516404,50:86816538631152,48:132818206237851,54:92739431698158,0:5448340318383198|Sleepy Zombie Animation Pack
a61|134222090358172|55|67355|20458||Money Hop Switch
a61|87536956012371|55|3771|20756||[🔥] She Bugging (Whatchu Gonna Do) - Khantrast
a61|81420534734372|55|107865|20682||Jeyke Funk Setalcix
b2|80|500|1362068|17757|51:619535834,55:619537468,53:619536621,52:619536283,50:619535616,48:619535091,54:619537096,0:131830033|Zombie Animation Pack
a61|83917238288783|55|163625|20475||cute dancy dance
a61|98918840942712|55|21250|20618||[BEST] Party Rock Anthem
a61|119424074146366|55|33206|20643||i got that feeling
a61|129945607703042|55|5646|20774||[OG] Pick it up, Make it jump
a61|95339769038863|55|97777|20392||inchworm
a61|83005132233615|55|11214|20672||Belly Dance
a61|121067193470437|55|39833|20583||🇧🇷Professora Six Seven (🇧🇷TT Dance Brasileño)
a61|93511411593120|55|215836|20308||/e fly
a61|104539498095025|55|103262|20434||Chinese Dance: Da Koto Nai [BEST]
a61|100038259121195|55|10227|20758||Housewife - TATE MCRAE
b2|155758204354290|300|36938|20663|51:114822686413694,55:139525865069063,53:130062168996362,52:90526784917601,50:88683402647046,48:94323572155517,54:83944244201171,0:6141598362822187|Realistic Male 01
a61|74716792202343|55|342043|20354||🕷️ Hornet's Spider Dance 🕷️
a61|119380816917253|55|6719|20715||Hunxho dance🎉
a61|126963611296305|55|35629|20310||SPIDERMAN HANG
a61|97062607769609|55|1550|20760||Needy Plancheey
a61|111378664166805|55|114709|20564||Moonwalk
b2|69389044614368|300|19366|20716|51:102756216550758,55:113225182914210,53:140387434393875,52:112796623197053,50:97882063072926,48:101572845244149,54:93587938155801,0:4809364250080525|R6 Modernized
a61|113702736944973|55|188041|20526||Yuji Jumping Edit
a61|92237689732858|55|71154|20309||Da Hood Stomp
a61|83142432500374|55|3560|20342||SEIZURE
a61|117373445253902|55|112118|20530||Iuno Moon Goddess Intro Idle / Wuthering WuWa
a61|109600145307918|55|16304|20336||Shuba Duck Dance
a61|131904940537599|55|26512|20618||Spongebob
a61|97567414491020|55|3299|20750||I cant control it nani
a61|137281407069627|55|5752|20608||Throw it in a circle
b1|239|0|10377375|17757|27:86499666,28:86499698,29:86499716,30:86499753,31:86499793,41:62724852,0:131929497,0:11166516435,78:10725638029,79:10725626210|Woman
a41|63690008|0|2810672|15261||Pal Hair
a41|451220849|0|890585|16990||Lavender Updo
b1|608|0|553267|18288|30:4637285693,29:4637157175,28:4637286849,31:4637289137,27:4637290950,41:4637431811,11:4637617396,12:4637618900,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:1992500252,79:15093144795,78:15093151872,76:15093184900,0:23452574175|Kenneth
b4|945|0|326392|19227|79:10687288296,78:10687293613,0:11164330909|Dylan Default
b4|947|0|191663|19230|79:10723855306,78:10723858600,0:11164879341|Devon Default
b1|979|0|233470|19311|29:11572074613,30:11572076845,28:11572079320,31:11572081357,27:11572083496,79:11572085825,41:11572095427,76:11572097774,77:11572100557,64:11572102984,69:11572105858,78:11573370910,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:11999916658,0:12018392032|Base Body - Riley
b1|607|0|877391|18288|29:4637262680,28:4637263998,30:4637263492,31:4637264878,27:4637265517,41:4637267557,11:4637603462,12:4637605284,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:1992514177,79:12945228337,78:12954144780,76:12945221663,0:23452567822|Lindsey
b1|985|0|546152|19317|29:11584231502,30:11584235843,28:11584238141,31:11584239464,27:11584241181,79:11584333045,78:11573370910,41:11625086208,76:11584281898,77:11584305059,64:11625089378,69:11625094461,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12005855118,0:12018445419|Base Body - Parker
b1|722|0|910553|18684|29:6445260402,30:6445262286,28:6445263379,31:6445265102,27:6445268819,41:6445270994,54:2510240941,48:2510230574,50:2510233257,51:2510235063,52:2510236649,55:2510242378,0:4793835913,0:6409517361052637,78:110708190434263,79:128985581083096,53:2510238627|Denny
b1|606|0|1088214|18288|29:4637119437,30:4637120072,28:4637120775,31:4637122096,27:4637151279,41:4637156063,11:4637611578,12:4637612548,0:2273580660,79:13253943097,78:13253945492,76:13253947686,0:23452555519|Cindy
b1|128|0|647906|17757|11:301808824,12:301810800,41:301819020,42:301820599,29:301822804,28:301822975,30:301823492,31:301823806,27:301824116,0:131830049,0:5479092465625354,79:115472650378106,78:78806108583090|Claire
b1|129|0|561644|17757|11:301807898,12:301810602,41:301818806,43:301820523,29:301822804,28:301822975,30:301823492,31:301823806,27:301824116,0:131929363,0:5479092465625354,78:78806108583090,79:115472650378106|Serena
b1|741|0|1728916|18695|29:6494051962,30:6494053789,28:6494055013,31:6494055897,27:6494056892,41:6494077172,54:2510240941,48:2510230574,50:2510233257,51:2510235063,52:2510236649,55:2510242378,0:4886052516,0:4733326728456126,79:85216210917123,78:80204915687167,53:2510238627|Linlin
b1|238|0|6148111|17757|41:62234425,27:86500008,28:86500036,29:86500054,30:86500064,31:86500078,0:131929496,0:11166682528,79:10725826963,78:10725833199|Man
b1|687|0|177508|18494|8:1772336109,27:4637151279,29:4637119437,31:4637122096,28:4637120775,30:4637120072,0:3314419321|Skyler
b1|337|0|1147620|17821|29:2492667589,30:2492671662,28:2492669375,31:2492670347,27:2492674027,41:2492675286,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:320899613,79:15093243863,78:15093245263,76:15093246364,0:23452384102|City Life Woman
a41|9243992729|0|35384|19082||Short and Sleek - Black
b1|573|0|717965|18162|29:3963861732,30:3963864909,28:3963867514,31:3963869770,27:3963871432,41:3963874672,11:3670737444,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:1545219396,79:12778883791,76:12778888565,0:23452504729,78:79356521114937|Oliver
b1|341|0|450659|17824|29:2499643947,30:2499644791,28:2499645445,31:2499646090,27:2499646611,41:2499654059,48:2510230574,50:2510233257,51:2510235063,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:321286948,0:4816446990634398,79:112187483939951,78:89173951438975|Squad Ghouls: Drop Dead Tedd
a41|9244021842|0|29838|19082||Side Part - Black
a41|376524487|0|1531818|16862||Blonde Spiked Hair
a41|3814474927|0|178527|18144||Cool Side Shave
b1|982|0|82539|19315|29:11572074613,30:11572076845,28:11572079320,31:11572081357,27:11572083496,79:11572085825,78:11573370910,41:11599969557,76:11572097774,77:11572100557,64:11599974694,69:11600036187,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12005811353,0:12018412906|Base Body - Peyton
b1|988|0|90334|19325|29:11702279057,30:11702282072,28:11702284438,31:11702286099,27:11702287641,79:11702291006,78:11573370910,76:11702295477,77:11702297008,64:11625089378,69:11625094461,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,41:6993754725,0:12092458560,0:12092466073|Base Body - Addison
a41|376526888|0|1813632|16862||Straight Blonde Hair
b1|109|0|3994948|17757|29:376530220,28:376531012,30:376531300,31:376531703,27:376532000,0:131830044|ROBLOX Boy
a41|7193442167|0|74157|18841||Pony Tail - Black
b1|980|0|302287|19313|29:11584231502,30:11584235843,28:11584238141,31:11584239464,27:11584241181,78:11573370910,41:11584287440,76:11584281898,77:11584305059,64:11584309807,69:11584311930,79:11584333045,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:11999909414,0:12018420127|Base Body - Cameron
b1|572|0|387543|18162|29:3963476651,30:3963479563,28:3963481369,31:3963483107,27:3963485362,41:3963490791,11:3670737444,48:2510230574,51:2510235063,50:2510233257,52:2510236649,53:2510238627,54:2510240941,55:2510242378,0:1545101850,79:12853000475,76:12853002044,77:12853004141,78:11573370910,0:23452806986|Summer
a41|7193448258|0|60747|18841||Wavy Middle Part - Brown
a41|9244038785|0|9014|19082||Surfer - Red
a67|6984765766|0|98038|18799||Zip Hoodie - Orange
a67|7192546798|0|107752|18841||Collared Leather Jacket - White
a67|8648397446|0|47779|19018||Parka - Brown
a64|9119670803|0|56769|19067||Striped T-Shirt - Black
a41|3814476174|0|116658|18144||Colorful Braids
a41|9174355709|0|47565|19074||Sideswept Dreads - Black
a41|9244095135|0|36859|19082||Pony Tail - Blonde
a41|9244111257|0|52546|19082||Wavy Middle Part - Black
a41|9174354743|0|27531|19074||Top Knot - Black
a41|6993754725|0|65272|18801||Straight Bangs - Black
b1|989|0|28338|19326|29:11702744222,30:11702745067,28:11702746286,31:11702748396,27:11702749784,79:11702751287,78:11573370910,76:11702755085,77:11702757409,64:11599974694,69:11600036187,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,41:9244021842,0:12093157062,0:12164825589|Base Body - Harper
a41|7193386173|0|25625|18841||Side Part - Blonde
a41|9244097555|0|33321|19082||Pony Tail - Brown
a41|9244089488|0|31551|19082||Medium Middle Part - Black
a67|8516648620|0|24837|19003||Business Coat - Striped Gray
a64|9112483644|0|42917|19067||Striped T-Shirt - White
b1|995|0|34684|19331|29:11748981874,30:11748983268,28:11748984354,31:11748985458,27:11748986529,79:11748988354,78:11573370910,76:11748989953,77:11748991080,64:11572102984,69:11572105858,41:9243987340,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12151441216,0:12151446317|Base Body - Billie
a41|7193445686|0|24451|18841||Wavy Middle Part - Blonde
b1|983|0|591481|19317|29:11572074613,30:11572076845,28:11572079320,31:11572081357,27:11572083496,79:11572085825,78:11573370910,41:11599969557,76:11572097774,77:11572100557,64:11599979943,69:11600038321,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12006364043,0:12006390917|Base Body - Charlie
a41|7193450455|0|21134|18841||Curly Afro - Black
a41|7193448988|0|31899|18841||Straight Bangs - Blonde
a41|7193401217|0|12596|18841||Short Fringe - Black
a67|7192547628|0|22669|18841||Collared Leather Jacket - Brown
b1|986|0|34543|19317|29:11584231502,30:11584235843,28:11584238141,31:11584239464,27:11584241181,79:11584333045,78:11573370910,41:11625086208,76:11584281898,77:11584305059,64:11625090876,69:11625095333,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12006493372,0:12006501116|Base Body - Devin
a41|7193449810|0|24926|18841||Straight Bangs - Brown
a41|7193444640|0|35667|18841||Pony Tail - Red
a41|9243987340|0|43469|19082||Short and Sleek - Blonde
a41|9174353649|0|20589|19074||Surfer - Black
a67|6984767443|0|30145|18799||Leather Jacket - Brown
b1|994|0|40848|19330|29:11740050465,30:11740052832,28:11740055375,31:11740057815,27:11740060397,79:11740063830,78:11573370910,76:11740066767,77:11740069153,64:11584309807,69:11584311930,41:9244095135,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12139530821,0:12139549305|Base Body - Jordan
b1|984|0|25919|19317|29:11572074613,30:11572076845,28:11572079320,31:11572081357,27:11572083496,79:11572085825,78:11573370910,41:11599969557,76:11572097774,77:11572100557,64:11600029136,69:11600040895,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12013400311,0:12018438463|Base Body - Glenn
a67|8516655378|0|30085|19003||Business Coat - Salmon
b1|992|0|27741|19327|29:11714033534,30:11714035598,28:11714037276,31:11714039415,27:11714041015,79:11714044513,78:11573370910,76:11714047676,77:11714050380,64:11625093004,69:11625096506,41:7193454569,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12109442982,0:12109435468|Base Body - Rene
b1|993|0|21968|19327|29:11715257112,30:11715258659,28:11715260558,31:11715262273,27:11715264057,79:11715265417,78:11573370910,76:11715267394,77:11715268504,64:11600029136,69:11600040895,41:7193452166,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12120409403,0:12148631978|Base Body - Andi
a67|8516638468|0|27788|19003||Business Coat - Gray
a41|9244057408|0|8268|19082||Top Knot - Blonde
b1|108|0|620262|17757|27:376547767,29:376547633,28:376547341,31:376547092,30:376546668,0:131830043|ROBLOX Girl
a41|9244114211|0|19045|19082||Wavy Middle Part - Red
a41|7193424874|0|5669|18841||Medium Middle Part - Blonde
b1|987|0|34636|19317|29:11584231502,30:11584235843,28:11584238141,31:11584239464,27:11584241181,79:11584333045,78:11573370910,41:11625086208,76:11584281898,77:11584305059,64:11625093004,69:11625096506,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12010906903,0:12010997529|Base Body - Kayden
a41|6993758617|0|12897|18801||Short and Sleek - Brown
a41|7193419595|0|12038|18841||Side Part - Brown
b1|991|0|22029|19327|29:11709862883,30:11709864101,28:11709865568,31:11709867346,27:11709869073,79:11709871094,78:11573370910,76:11709883139,77:11709884954,64:11625090876,69:11625095333,41:9244111257,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12103090750,0:12164762749|Base Body - Dawson
a41|7193405096|0|9447|18841||Curly Fade - Black
a41|9244122897|0|23079|19082||Straight Bangs - Red
a41|376527350|0|988469|16862||Black Ponytail
a41|9244148336|0|9457|19082||Braided Hair - Blonde
a41|9244125859|0|6829|19082||Curly Afro - Blonde
a41|9244067444|0|12401|19082||Sideswept Dreads - Blonde
a41|7193454569|0|7557|18841||Braided Hair - Black
a41|7193397693|0|4975|18841||Short Fringe - Blonde
a41|376548738|0|1032681|16863||Brown Charmer Hair
b1|990|0|10827|19326|30:11709141448,28:11709143116,29:11709138329,31:11709144753,27:11709146274,79:11709148634,78:11573370910,76:11709149939,77:11709152004,64:11599979943,69:11600038321,41:9174353649,48:11600317961,50:11600319649,51:11600321661,52:11600324801,53:11600327265,54:11600329588,55:11600331426,0:12102387230,0:12102399757|Base Body - Robin
a41|9244029916|0|6119|19082||Surfer - Blonde
a41|9243995099|0|12038|19082||Short and Sleek - Red
a41|9244024443|0|9008|19082||Side Part - Red
a41|9244033194|0|8765|19082||Surfer - Brown
a41|9244060144|0|8600|19082||Top Knot - Brown
a41|9244070571|0|12862|19082||Sideswept Dreads - Brown
a41|7193437847|0|7762|18841||Medium Middle Part - Brown
a41|7193451306|0|6971|18841||Curly Afro - Cool Brown
a41|9244010432|0|6040|19082||Curly Fade - Brown
a41|9244150641|0|6286|19082||Braided Hair - Cool Brown
a41|9244008307|0|2377|19082||Curly Fade - Blonde
a41|9243976603|0|4108|19082||Short Fringe - Brown
a41|9244145658|0|2536|19082||Short Curls - Red
a41|9244064248|0|6381|19082||Top Knot - Red
a41|9244091757|0|5363|19082||Medium Middle Part - Red
a41|9243983205|0|2614|19082||Short Fringe - Red
a41|9244014391|0|3127|19082||Curly Fade - Red
a41|9244131570|0|3667|19082||Curly Afro - Red
a41|7193455510|0|9169|18841||Braided Hair - Red
a41|9244082349|0|6047|19082||Sideswept Dreads - Red
a41|9244134513|0|3617|19082||Short Curls - Blonde
a41|9244137452|0|2409|19082||Short Curls - Cool Brown
a41|7193452166|0|7418|18841||Short Curls - Black
b4|171532943531154|75|32673|20756|78:14618207727,79:71010399434306,0:5181615370217068|Skull With Hands Head
a41|62234425|0|115107|15238||Brown Hair
a64|135140990251255|0|42165|20265||Roblox Learn Jadore Tanktop
b1|311|175|2511490|17757|27:27112025,28:27112039,29:27112052,30:27112056,31:27112068,0:131929576|Robloxian 2.0
a65|89625985724916|115|7590|20772||Buzz Cut Pig Suit
a65|125296178358356|115|2604|20774||Dumb Buff Starfish Suit
a65|113095646569504|115|17837|20783||Korblox
a67|122028271284726|70|23709|20406||Winter Puffer Jacket Oversized Black Brown
a65|105829221015935|55|1211|20777||Winter Silly Happy Starfish
a65|107337658340746|140|2947|20774||Buff Starfish Suit
a65|72799700238808|60|1595|20629||Pigeon Suit
a66|78823652285940|75|31863|20540||Y2K Stylish Saggy Skull Boxer Jean (Black N White)
a66|94403064396090|75|11832|20374||Christmas
a66|109837605892174|75|11455|20476||Black Distressed Designer Jeans w/ Boots
b3|74107260949179|60|51641|20457|71:125305177060635,70:122911280543984,0:820050243906722|Fluffy Fur Boots
a68|92017324259382|65|12045|20748||♡ ꒰ kawaii black japanese gym tracksuit ꒱ ♡
b3|100345139072738|60|4078|20690|71:79043610697991,70:97093842809434,0:5615681392073650|McQueen Slippers
a66|70382964044932|75|12562|20559||1.0 Blocky Baggy Cross Jeans w/ Chain & Shoes
a67|102176278810502|0|481|20788||The Armoured Gold Blazer
a68|104094702248260|65|4906|20768||꒰ : cute white winter puffer jacket
a67|79870355265518|70|10011|20713||Luxury Fur Coat - White
a66|95705942480509|75|13874|20340||Y2K Jeans n Boots light blue
b3|228902363078455|60|21075|20397|70:72093499254495,71:99694743174257,0:4393231199920194|♡ cute deer fawn fluffy winter boots
a68|80149908686361|70|6536|20752||Coquette Bow Knit Sweater w/ Necklace (Cream)
a65|108001650912067|115|1611|20782||Christmas Happy Hamster Suit
b3|24936635572764|60|10022|20685|70:97095660472073,71:73120264226899,0:5465664391412648|3.0 Brown Suede Clog Boots Leg Warmer Shoes Y2K
a64|124893737419785|65|1677|20031||Red Holdable Candy Cane 🎄
a65|18303617136|65|4859|19906||Tank Top Black Silver Cross Chain
a67|11755691481|120|16166|19332||Christmas Santa Outfit (1.0)
a64|100318794904179|65|4885|20631||Brown Y2K Varsity Jersey Set Leopard Crop Top 23
a68|70513348073026|65|5800|20764||♡ Neko Winter Cozy Kawaii Christmas Hoodie in red
a67|104512010626084|115|616|20760||Dark Galaxy Anime Scythe Boy
a66|118283845023848|75|3948|20772||KEJU_Skin Celana love pink
a65|100076928776528|65|1624|20746||Gojo (♾️)
a65|94833384496266|115|1092|20772||Cursed IShowSpeed Triple T Suit
b3|168462398237894|60|26723|20456|71:135454581367054,70:105095511342614,0:2587951854727198|Black Fur Boots
a65|122731872083603|115|1745|20771||Fat Freddy Suit
a67|122689372214872|120|84832|20221||Cute Plushie Shark Onesie - Black
a65|84046167303672|115|9801|20769||Meme Milk Cat Suit
a65|93225234666692|70|4131|20397||1.0 Santa Top
a65|99893744024516|65|1690|20764||Sparkle Santa Fur Christmas Corset
b3|34930245975835|60|6526|20371|70:88514508939155,71:124554082299144,0:3334172074022848|Christmas
a64|135353564951926|65|26798|20625||Y2K Goth Lace Up Top w/ Bell Sleeves (Black)
a67|100817590017299|0|56|20774||MilkXP Varsity Jacket
a68|72912178739056|70|14162|20733||Y2K Grunge Leather posed jacket (Black X White)
a66|105584736415432|0|298|20788||The Armoured Karat Cargos
a67|72031969903008|70|29941|20662||Black fur crop jacket with fur collar n fur cuffs
a65|126308179047806|65|5745|20397||1.0 Christmas Flannel Hoodie
a65|120273182256531|60|976|20762||Santa Sleigh & Reindeer [COMBO ITEM]
a65|101280990826700|115|2740|20750||Midas in France (2/2)
a66|105589844216517|75|100863|20251||1.0 Blocky Amir Jeans and Shoes
a66|84646291272127|75|13810|20117||Basic Pjs w/ Black Shoes
a64|134912587221164|120|26240|20410||Arab Sheikh's Suit
b3|44713259518768|60|2566|20409|70:109236928229948,71:109952710319032,0:794789847310408|Christmas
a67|77320963564953|70|95485|19960||Black Fingerless Gloves 3.0
b3|246537587381256|60|11325|20629|71:117627105602599,70:105241916696779,0:4893620134825931|black fur boots w stripes spikes and studs
a67|135468882273589|115|6558|20696||Silver Galaxy Reaper
a66|126618659354753|75|4686|20374||Christmas
a67|136169127902945|60|3651|20426||Fur Wrist Cuffs White
b3|65869954772872|60|22900|20389|70:97863336249183,71:115572687862413,0:3542842518365208|Y2K Fur Boots
a66|90993071821230|75|7980|20722||Black Y2K Baggy Cargo Denim
b3|155208184404566|60|23297|20349|71:74609290836570,70:115440679762371,0:4335952977157380|McQueen Crock Cloggs
a66|115631558959195|120|2639|20764||Santa Fur Christmas
a67|126988883165767|70|3892|20772||Thai Fertilizer Shirt เสื้อปุ๋ยไทยผ้าขาวม้า [ยาว]
a66|78990847951023|75|23916|20357||White Sweatpants & Sneakers
a68|91972219861288|65|8433|20762||♡ Neko Winter Cozy Kawaii Christmas Hoodie in Pink
a68|71680708068004|70|993|20752||Coquette Bow Knit Sweater w/ Necklace (Red)
b3|7122370145429|60|28180|20198|70:89438115872840,71:89894672120441,0:1406945749582872|Monster slippers [Black]
a67|94286115893637|70|1825|20762||Y2K Leopard Print Hooded Jacket w/ Chain (Black)
a65|17512227553|60|24577|19859||JJK Cursed Energy Fist - Blue
a65|109537958593976|90|2349|20725||Cursed Kanye Suit
a65|126544934364885|60|4280|20659||Cartoony Red Glow Aura Fists
b3|72921296540307|60|25735|20322|70:138346591763995,71:130633612023739,0:146003345031426|3.0 Boots Leg Warmers Brown Fur Slippers Shoes Y2K
a66|80952869721947|75|2952|20406||Christmas
b3|239945183255913|60|6624|20461|70:125546245389980,71:106611875847139,0:3508006357917429|Black Ye Slides w Socks Slippers Shoes Warmers y2k
b3|631774535637|60|19427|20643|71:95110804854576,70:120882088281605,0:6740073082078326|black emo punk gothic spiked fur boots with studs
a65|86762374036333|65|1126|20697||Monster Garou (✔)
b3|240865010755436|60|8393|20689|71:125200804184518,70:82192269182113,0:5404269291588005|Brown Fall Buckle Boots
a66|135116289495621|65|45325|20197||Ride Chicken Jockey
a65|118697345771939|60|2077|20659||Cartoony White Glow Aura Fists
a67|96823446599737|65|3239|20675||Demonic Thorn Aura
a65|117130516899286|60|2249|20542||Black Crop Top w/ Jean Shorts
b3|6742264343074|60|2366|20385|70:78830141988027,71:97930915882799,0:2696926455717547|Christmas
a65|70737100157401|115|18671|20758||Headless
b3|116228462988955|60|6722|20559|70:96440781194306,71:133633237451255,0:4878337674757272|gothic emo studded fur boots white 1.0 / 3.0
a67|139298724820490|70|11946|20259||Patel Iced Out Watch
a67|126798960860832|70|98020|20348||Cinnamoroll Comfy Blanket 3.0
a65|74021038946450|60|927|20749||✅ Golden
b3|186910383169890|60|1568|20411|71:98317340187782,70:85006401373086,0:1935949332789913|♡ Christmas Reindeer Slippers
b3|245095929482347|60|24706|20180|71:116667470860298,70:84700863634231,0:4153704936971963|Doll Platforms Low Red
a65|15218579614|70|8408|19660||Santa Christmas Gloves
a64|79910697840261|60|4717|20376||Black Fingerless Gloves
a65|119369007773840|115|13273|20751||Drake Minion Suit
a67|101443227254620|120|23291|20413||Cute Hamster Christmas Tree Costume
a67|106768208158133|70|5805|20000||Fluffy Santa Christmas Arm Warmers
a67|140309890349876|70|5073|20682||Black Faux Fur Crop Aviator Black Fur Cuffs Jacket
a65|89871368510830|60|23487|20188||Fake Murder MM2 Troll
b3|262383038978572|60|14932|20372|70:80323749893520,71:136837555376524,0:1181540729007252|blue red camo cartoony shark slides
b3|107052799451690|60|8336|20397|70:70747239516658,71:113786127494161,0:4339502042032066|♡ cute white fluffy winter boots
a67|106121373161619|65|5964|20663||♡ Cute White Music Note Hoodie
a64|116333928091814|70|3188|20664||Draped Hooded Layer Top (Grey-White)
b3|19092663708404|60|34321|20180|71:101666678843846,70:86257037805163,0:2696172538604111|Black Doll Platforms Low
a69|104594398953840|60|22141|20269||Poop Stained Hearts
a67|121299372793809|120|72215|20347||Bartholomew Bear Bee Costume
b3|132049778239903|60|7596|20456|71:89821393685769,70:127035932606083,0:1868736195393821|White Fur Boots
b3|122356936545821|60|20977|20389|71:120376877054464,70:79823013124534,0:3268723190097178|Y2K Fur Boots
b3|120452023049632|60|3997|20394|71:98058968385001,70:140293301074296,0:4094446489813341|Christmas
a66|132728234862724|75|167|20764||Plaid Grinch Christmas Pants
b3|160554657058910|60|28499|20203|70:129919095982810,71:102319045635011,0:893774769519352|Jey 4's White-Black
a68|101106910590580|70|21489|20543||Cozy Baggy Kitty Sweater (White&Black)
a68|119675290229562|70|5362|20730||Cute Bow Knit Cardigan (Black N White)
a64|99002518961778|65|24377|20625||Y2K Goth Lace Up Top w/ Bell Sleeves (White)
a65|135726095366567|60|27176|20104||Very Long Pink Nails
a67|81201672486992|70|6835|20558||Both Hands Designer Gold Bracelets
a66|113729290242994|75|1377|20734||Formal Baggy Businessman Smart Suit Pants Black
a67|97813302053385|70|2556|20607||Punisher style Black leather punk chain coat
a66|120894616954061|75|988|20402||Christmas 1.0 Blocky Santa Pants
b3|155332838727023|60|50150|20192|71:94880807456770,70:140311311736304,0:3559017914180017|Famous Big Feet Human
a67|75705117531220|70|179|20769||Christmas Grinch Jacket
a68|130679948146167|70|16105|20389||arm warmers black
a67|129693939501438|70|6817|20649||Money Spread Hoodie
a65|105076761743639|65|173|20764||Plaid Grinch Christmas Pajama Top
a67|95090429631234|70|3548|20404||Kawaii Rudolph The Reindeer Hooded Jacket
a68|117376025257191|70|25525|20169||Soft Cute Arm Warmers (White)
b3|10092510768735|60|35750|20559|70:100011472302036,71:93307028628609,0:5136671590269900|gothic emo studded fur boots black 1.0 / 3.0
a67|139747371973972|70|9852|20595||Black Detective Belt Trench Coat
a65|140490446933294|115|378|20790||Korblox
a65|89759303967665|70|2253|20418||Christmas Santa Top
a68|97979359309058|70|10796|20645||Brown Cozy Off Shoulder Knit Sweater
b3|223266064277482|60|6166|20322|71:138819895809256,70:84086486700381,0:3829864277915464|3.0 Boots Leg Warmers White Fur Slippers Shoes Y2K
a66|127977506557958|75|3059|20339||Y2K Jeans n Boots Dark Blue
a65|87103933600599|120|20595|20178||BIkini Swimsuit Hot Pink
a68|127732074536771|65|4681|20693||Cute Cozy Knitted Sweater (Black)
a66|15226422334|75|35080|19661||Cozy Winter Slippers - Brown
a65|138461590692409|65|5795|20710||Striped Shirt with Shoulder Sweater
a66|114964013137946|75|5411|20391||Super Sweatpants (Black)
a66|94077699740919|75|13991|20542||Vintage Baggy Skater Pants (Black)
a65|78578653249347|115|5712|20752||Make Up Shrek Suit
b3|102511940912516|60|4960|20255|71:109758784286773,70:128125952613408,0:1550163933399324|Summer Slippers
a68|77651915929711|70|3733|20649||Cute Preppy Knit Shirt (Black)
a68|97041787086801|70|1248|20395||Christmas
a66|109086594527619|75|746|20405||Christmas
a65|72847067374932|65|1163|20779||EZS - Cream Zip Vest Shirt
a64|103150422452233|65|2871|20705||Ditsy Print Bow Halter Bubble Top (White)
a65|127153815305544|70|1234|20642||✅ Black
a67|112540074543585|70|10568|20684||Kawaii Gyaru Cyan & Pink Bangles
a66|98714450565309|75|15858|20516||Celana Cargo Hitam & Putih RAZOR FAMS
b3|114127636773051|60|1262|20743|71:105221549094825,70:133234909203351,0:6184088863108854|White Chunky Designer Sneakers w/ Socks
a66|97688458070193|75|1662|20540||Y2K Stylish Saggy Skull Boxer Jeans (White )
a67|137202551609942|70|10220|20608||Baggy Pullover Zipper Jacket (White)
b3|88830079752991|60|2818|20427|70:92497660095780,71:135595337719681,0:3181391550770197|3.0 Platform Slippers Brown Shoes Fluffy Boots y2k
a67|111685400991891|70|9700|20696||ʚ♡ɞ oversized vkei emo black leather jacket fur
a65|98978556176356|115|566|20772||Scary Meme Cat Suit
a67|112239775771437|60|13924|20486||Cute Ruffled Bow Sleeves in Pink
a66|137146416353285|75|13132|20542||Vintage Baggy Skater Pants (Light Blue)
a67|91880513003968|70|875|20773||FS - Croptop Jacket White Checkerboard
a67|75947760818583|65|8543|20231||(1.0) White Double Outline Avatar Aura
a65|107451463616551|115|13737|20754||Goofy Starfish Suit
a66|131045238456888|65|1278|20751||Y2K Washed Blue Jorts with Bandana & Boots
a67|121346856825781|70|14898|20527||Baggy zipper Streetwear jacket (Brown)
a64|87981438770195|65|1074|20664||Draped Hooded Layer Top (Black-White)
a67|119694360722474|60|80780|20088||punk emo alternative spiked bracelets set
a67|74745855000324|70|143|20769||Christmas Snowflake Jacket
a67|85882571164348|70|14021|20620||3.0 gothic black gloves w emo bracelets piercings
b3|243989199665839|60|9955|20349|70:114435384457364,71:75355062925496,0:3577134371335038|ONE TOE FEET
a67|82917242661627|70|14136|20432||Tactical Gangster White Jacket Set
a65|138019882538107|70|3367|20403||White Fuzzy Winter Gloves
a69|87371802535785|65|2528|20698||Emo Mini Black Shorts
]==]
function shop.localPages(group,word,sort)
	local info=shop.groups[group]
	local allowed={}
	for key=2,3 do
		for name in (info[key] or ""):gmatch("%S+") do
			allowed[(key==2 and "a" or "b")..name]=true
		end
	end
	local terms={}
	local q=word:lower()
	for term in q:gmatch("%S+") do
		-- The category already expresses these generic clothing words.
		if not ((group==3 and term=="shirt") or (group==4 and term=="pants")
			or (group==8 and term=="hair") or (group==7 and term=="shoes")) then
			terms[#terms+1]=term
		end
	end
	local matches={}
	local function match(name)
		if #terms==0 then return true end
		local lower=name:lower()
		for _,term in ipairs(terms) do if not lower:find(term,1,true) then return false end end
		return true
	end
	for kind,num,id,price,likes,created,parts,title in shop.index:gmatch("([ab])(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|([^|]*)|([^\n]+)") do
		local typeId=tonumber(num)
		local name=kind=="a" and shop.numeric[typeId] or shop.bundleTypes[typeId]
		if name and (group==1 or (group==32 and price=="0") or allowed[kind..name]) and match(title) then
			matches[#matches+1]={kind,typeId,tonumber(id),tonumber(price),tonumber(likes),tonumber(created),parts,title}
		end
	end
	local column=({[3]=6,[4]=4,[5]=5,[6]=4})[sort]
	if column then
		table.sort(matches,function(a,b)
			if a[column]==b[column] then return a[3]<b[3] end
			if sort==4 then return a[column]<b[column] end
			return a[column]>b[column]
		end)
	end
	local feed={first=1,IsFinished=#matches<=60,total=#matches}
	function feed:AdvanceToNextPageAsync()
		self.first=self.first+60
		self.IsFinished=self.first+59>=#matches
	end
	function feed:GetCurrentPage()
		local rows={}
		for i=self.first,math.min(self.first+59,#matches) do
			local v=matches[i]
			local row={Id=v[3],Price=v[4],Name=v[8]}
			if v[1]=="a" then
				row.ItemType="Asset"
				row.AssetType=v[2]
			else
				row.ItemType="Bundle"
				row.BundleType=v[2]
				row.BundledItems={}
				for code,item in v[7]:gmatch("(%d+):(%d+)") do
					table.insert(row.BundledItems,{Type=code=="0" and "UserOutfit" or "Asset",
						AssetType=tonumber(code),Id=tonumber(item)})
				end
			end
			rows[#rows+1]=row
		end
		return rows
	end
	return feed
end
function shop.params(filter,word,group)
	local params=CatalogSearchParams.new()
	local info=shop.groups[group]
	for key,enum in ipairs({Enum.AvatarAssetType,Enum.BundleType}) do
		local names=info[key+1]
		if names then
			local choices={}
			for name in names:gmatch("%S+") do
				local ok,v=pcall(function() return enum[name] end)
				if ok and v then choices[#choices+1]=v end
			end
			if #choices>0 then
				if key==1 then params.AssetTypes=choices else params.BundleTypes=choices end
			elseif not (info[2] and info[3]) then
				error("Phiên bản Roblox chưa hỗ trợ "..info[1])
			end
		end
	end
	if group==32 then params.MaxPrice=0 end
	local creator,term=word:match("^by:([^|]+)|?(.*)$")
	if creator then params.CreatorName=creator word=term end
	params.IncludeOffSale=shop.includeOff==true
	params.SearchKeyword=word
	params.Limit=60
	params.SortType=({Enum.CatalogSortType.Relevance,Enum.CatalogSortType.Bestselling,
		Enum.CatalogSortType.RecentlyCreated,Enum.CatalogSortType.PriceLowToHigh,
		Enum.CatalogSortType.MostFavorited,Enum.CatalogSortType.PriceHighToLow})[filter]
	return params
end
local function beginFeed()
	shop.split=nil
	shop.localResults=false
	request=request+1
	busy,failed,pages=false,false,nil
	results,seen={},{}
	glass.say(empty,"Đang tải…")
	render(results,true,true)
end
fetch=function(advance,initial)
	if closing or busy or tab~="catalog" then return end
	if advance and (not pages or pages.IsFinished) then return end
	local token=request
	local filter,word,group=category,shop.keyword or query,shop.group
	local page=pages
	local localResults=shop.localResults
	busy=true
	failed=false
	draw()
	if #results==0 then glass.say(empty,"Đang tải…") end
	local ok,err=pcall(function()
		if (group==47 or group==48) and not shop.direct(word) then
			local source=advance and page or shop.outfitFeed(group,word,filter)
			local initial=#results
			for _=1,3 do
				local batch=source:nextPage()
				if token~=request or closing then return end
				pages=source
				for _,e in ipairs(batch) do
					if not seen[e.id] then results[#results+1]=e seen[e.id]=true end
				end
				if source.IsFinished or #results>initial then break end
			end
			return
		end
		if not advance then
			local direct=shop.lookup(word)
			if direct then
				if closing or token~=request then return end
				if direct.entry then results[1]=direct.entry else addRows({direct},true) end
				pages=nil
				return
			end
			if shop.offlineMode and not word:match("^by:") then
				page=shop.localPages(group,word,filter)
				localResults=true
			else
				local params=shop.params(filter,word,group)
				local editor=game:GetService("AvatarEditorService")
				page=editor:SearchCatalogAsync(params)
				if initial and token==request and not closing then results,seen={},{} end
			end
		else
			page:AdvanceToNextPageAsync()
		end
		if closing or token~=request then return end
		pages=page
		local oldSize=#results
		addRows(page:GetCurrentPage())
		-- Move past sparse result pages while keeping request bursts bounded.
		for _=1,2 do
			if #results>oldSize or page.IsFinished then break end
			page:AdvanceToNextPageAsync()
			if closing or token~=request then return end
			addRows(page:GetCurrentPage())
		end
	end)
	if closing or token~=request then return end
	busy=false
	failed=not ok
	if group<47 and not advance and not shop.offlineMode and not shop.direct(word) and #results==0
		and not word:match("^by:") and (not ok or group==19) then
		local fallback=shop.localPages(group,word,filter)
		if fallback.total>0 then
			pages=fallback
			localResults=true
			failed=false
			addRows(fallback:GetCurrentPage())
		end
	end
	shop.localResults=localResults
	if tab~="catalog" or shop.split then return end
	if #results>0 and ((not advance and scrollY()<5) or not hero.Visible) then selected=results[1] end
	glass.say(empty,ok and "Thử từ khóa khác hoặc đổi danh mục." or "Chạm kính lúp để thử lại.")
	render(results,false)
	if not ok then
		issue("Catalog",err)
		if localResults then status("Catalog bận · Bấm Tìm để thử lại")
		elseif #results>0 then status("Catalog chưa phản hồi · Thử lại để tải tiếp") end
	else
		local count=localResults and (#results.."/"..pages.total.." mục dự phòng") or (#results.." kết quả")
		if pages and pages.IsFinished and not localResults then count=count.." · Hết trang Roblox" end
		status(count..(canLoad() and "  ·  Cuộn để xem thêm" or ""))
	end
end
local function reload(infer)
	if closing then return end
	query=input.Text:match("^%s*(.-)%s*$")
	local auto,term=shop.parse(query)
	if shop.direct(query) or query:match("^by:") then shop.offlineMode=false end
	if (shop.group==47 or shop.group==48) and infer and auto~=19 then term=query infer=false end
	if infer and auto then shop.group=auto end
	if infer and not auto and shop.inferred then shop.group=1 end
	if infer then shop.inferred=auto~=nil end
	shop.keyword=term
	shop.revealGroup()
	markFilters()
	beginFeed()
	fetch(false)
end
function shop.selectGroup(n)
	if shop.hideSuggestions then shop.hideSuggestions() end
	if tab~="catalog" then return end
	menu.Visible=false
	shop.inferred=false
	if n~=shop.group or shop.direct(input.Text) then input.Text="" end
	if n>=47 then shop.offlineMode=false end
	shop.group=n
	reload(false)
end
for i,button in ipairs(shop.buttons) do
	local n=i
	glass.tap(button,function() shop.selectGroup(n) end)
	if shop.quick[n] then glass.tap(shop.quick[n],function() shop.selectGroup(n) end) end
end
glass.tap(shop.off,function()
	shop.includeOff=not shop.includeOff
	shop.offlineMode=false
	menu.Visible=false
	reload(false)
end)
glass.tap(shop.localOnly,function()
	shop.offlineMode=not shop.offlineMode
	shop.includeOff=not shop.offlineMode
	menu.Visible=false
	reload(false)
end)
local function clearFilters()
	shop.includeOff,shop.offlineMode=true,false
	input.Text=""
	category=1
	shop.selectGroup(1)
end
shop.reset.Activated:Connect(clearFilters)
local catalogScroll=0
local previousTab="catalog"
local serverQuery=""
local function studioTab(key)
	return key=="catalog" or key=="server" or key=="picks"
end
updateLine=function()
	if not wardrobe.Visible then return end
	local index=tab=="server" and 2 or (tab=="picks" and 3 or 1)
	shop.selectTab(index,layoutWidth)
	for i,b in ipairs(nav) do
		local label=shop.navLabel[i]
		glass.paint(label,"TextColor3",i==index and ink or muted)
		label.Font=i==index and Enum.Font.GothamBold or Enum.Font.GothamMedium
		glass.tint(shop.navIcon[i],i==index and ink or muted)
	end
end
show=function(nextTab)
	if shop.dismiss then shop.dismiss() end
	if tab=="catalog" then
		catalogScroll=shop.split and shop.split.scroll or grid.CanvasPosition.Y
		if shop.split then selected=shop.split.entry shop.split=nil end
		shop.catalogSelection=selected
	end
	if tab=="server" then serverQuery=input.Text end
	if studioTab(tab) then previousTab=tab end
	if nextTab~=tab then
		if drag and drag.frame then drag=nil end
		grid.Visible=false
		shop.blank.Visible=false
		shop.unloadGrid()
	end
	tab=nextTab
	menu.Visible=false
	wardrobe.Visible=studioTab(tab)
	closet.Visible=wardrobe.Visible
	extras.Visible=not wardrobe.Visible
	sys.Visible=tab=="system"
	gfx.Visible=tab=="graphics"
	glass.say(section,sys.Visible and "Chụp ảnh & cài đặt" or "Giảm lag")
	highlight(settings,sys.Visible)
	highlight(graphics,gfx.Visible)
	markFilters()
	updateLine()

	shop.inspect.Visible=not loading
	shop.heroLayout()
	saveSet.Visible=shop.disk==true and preview~=nil and not pinned[preview.savedKey] and not loading and wardrobe.Visible
	if shop.footerLayout then shop.footerLayout(shop.panelWidth) else message.Size=UDim2.fromOffset(shop.panelWidth-(saveSet.Visible and 234 or 146),40) end
	if not wardrobe.Visible then shop.tray.Visible=false message.Visible=false dot.Visible=false undo.Visible=false shop.unloadGrid() return end
	hero.Visible=true
	undo.Visible=true
	local isServer=tab=="server"
	playerSearch=isServer
	input.Visible=tab~="picks"
	search.Visible=input.Visible
	sortButton.Visible=tab=="catalog"
	shop.placeSearch(layoutWidth,isServer)
	input.PlaceholderText=glass.translate(isServer and "Tên hoặc @username" or "Tên, ID, @user")
	input.Text=isServer and serverQuery or query
	shop.syncField()
	if tab=="catalog" then
		glass.say(empty,busy and "Đang tải…" or "Không có kết quả. Thử từ khóa khác.")
		selected=shop.catalogSelection or results[1] or featured[1]
		render(results,false)
		grid.CanvasPosition=Vector2.new(0,catalogScroll)
		draw()
		status("Chọn Bộ skin để thử cả bộ.")
	elseif tab=="picks" then
		shop.collection()
		status("Chọn một bộ để mặc lại.")
	elseif isServer then
		roster(true)
	end
end
back.Activated:Connect(function() show(previousTab) end)
server.Activated:Connect(function() show("server") end)
local function doSearch()
	if shop.remember and tab=="catalog" then shop.remember(input.Text) end
	menu.Visible=false
	if tab=="server" then roster(true) return end
	if tab~="catalog" then return end
	category=1
	markFilters()
	reload(true)
end
function shop.clearWord()
	shop.hideSuggestions()
	input.Text=""
	shop.syncField()
	if tab=="server" then roster(true) elseif tab=="catalog" then reload(true) end
end
shop.erase.Activated:Connect(shop.clearWord)
shop.blankAction.Activated:Connect(function()
	if tab=="catalog" and failed then reload(true)
	elseif tab=="catalog" then clearFilters()
	elseif tab=="server" and input.Text~="" then shop.clearWord()
	else show("catalog") end
end)
sortButton.Activated:Connect(function() shop.hideSuggestions() menu.Visible=not menu.Visible end)
for i,button in ipairs(filters) do
	local n=i
	glass.tap(button,function()
		menu.Visible=false
		if tab~="catalog" then return end
		category=n
		markFilters()
		reload()
	end)
end
for i,button in ipairs(shelves) do
	local n=i
	button.Activated:Connect(function()
		if tab~="picks" then return end
		shelf=n
		markFilters()
		shop.collection()
	end)
end
favorite.Activated:Connect(function()
	if selected.saved or loading then return end
	if pinned[selected.id] then
		pinned[selected.id]=nil
		status("Đã bỏ lưu "..selected.title)
	else
		local pin=(preview and preview.entry.id==selected.id) and preview.entry or selected
		if pin.baseSlot then pin=table.clone(pin) pin.baseSlot=nil end
		pinned[selected.id]=pin

	end
	shop.syncWheel()
	shop.persist()
	if tab=="picks" and shelf==2 then shop.collection() else refresh() end
end)
local lastY=0
for _,list in ipairs({shop.searchGrid,shop.savedGrid}) do
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if list~=grid or drawing or closing or shop.resizing or not closet.Visible or not grid.Visible then return end
		local y=scrollY()
		local down=y>lastY
		lastY=y
		if tab=="picks" or lastRow~=math.max(0,math.floor(y/rowH+.001)-1) then draw() end
		if down and y>10 and tab=="catalog" and not busy and not failed and canLoad()
		   and y+gridH>=math.ceil(#visible/columns)*rowH-70 then
			fetch(true)
		end
	end)
end
local function fold()
	if shop.dismiss then shop.dismiss() end
	drag=nil
	glass.moveMenu(0,0)
	shop.closeRoom()
	menu.Visible=false
	panel.Visible=false
	shop.suspend()
	glass.depth(false)
	opener.Visible=true
end
hide.Activated:Connect(fold)
picks.Activated:Connect(function() shelf=next(pinned) and 2 or 1 show("picks") end)
browse.Activated:Connect(function() show("catalog") end)
graphics.Activated:Connect(function() show(tab=="graphics" and previousTab or "graphics") end)
settings.Activated:Connect(function() show(tab=="system" and previousTab or "system") end)
search.Activated:Connect(doSearch)
glass.tap(more,function() if failed and not pages then reload() else fetch(true) end end)
input.FocusLost:Connect(function(enter)
	glass.paint(shop.focusEdge,"Color",glass.white)
	shop.focusEdge.Transparency=.46
	if enter then doSearch() end
end)
undo.Activated:Connect(function() if clearPreview()~=false then status("Đã về nhân vật gốc.") end end)
local duration=10
timer.Activated:Connect(function()
	duration=duration==10 and 20 or (duration==20 and 5 or 10)
	glass.say(timer,"Ẩn trong "..duration.."s")
	glass.say(photo,"Ẩn menu để chụp ảnh")
end)
photo.Activated:Connect(function()
	if closing then return end
	fold()
	gui.Enabled=false
	task.delay(duration,function() if not closing then gui.Enabled=true end end)
end)
local respawn=player.CharacterRemoving:Connect(function()
	shop.restoreWheel()
	local old=resumeLook
	if preview then
		old=snapshot(preview,preview.entry.id,preview.entry.title)
		old.transient=true
	end
	clearPreview(true)
	resumeLook=old
	if old then status("Sẽ mặc lại khi hồi sinh.") end
end)
local returned=player.CharacterAdded:Connect(function(char)
	task.defer(function()
		if closing or #shop.shortcuts()==0 then return end
		local h=char:WaitForChild("Humanoid",8)
		if h then h:WaitForChild("HumanoidDescription",8) end
		if char==player.Character and not closing then shop.syncWheel() end
	end)
	local old=resumeLook
	if not old or closing then if not closing then shop.updatePortrait() end return end
	local token=wearID
	task.defer(function()
		if not char:WaitForChild("Humanoid",8) or not char:WaitForChild("HumanoidRootPart",8) then
			if token==wearID and not closing then status("Chưa thể mặc lại trên nhân vật này.",true) end
			return
		end
		if closing or token~=wearID or char~=player.Character or resumeLook~=old then return end
		wear(old)
	end)
end)
-- Community draws public profiles and real outfit IDs. Outfit mixes have separate labels.
do
	local creators={
		{1658312600,"n_anor","black"},
		{1540281752,"ilubmiboyfie","black"},
		{2458451965,"HMOFShmofs","black"},
		{1511012821,"borrowedskies","black"},
		{1246236749,"Wnt9999","black"},
		{1816736105,"PaarthTDX","black"},
		{2204221357,"reinventingthesteeI","black"},
		{2884475230,"xaestxrism","black"},
		{1780192658,"Quack_manS","black"},
		{875203,"RobinCaudillo","black"},
		{1444387529,"adria0084","black"},
		{10697995102,"KV_atom","black"},
		{2210750501,"odscyt","black"},
		{2262573293,"lilx6s","black"},
		{100275771,"swtmiel","black"},
		{70343582,"nopethenoob","black"},
		{6171012253,"Sang_Hee94","black"},
		{3589366066,"omgroplox6","black"},
		{102984506,"LoR_Cheesed","black"},
		{68204541,"zensitive","black"},
		{2893447927,"Shibvuya","coquette"},
		{754248405,"rottinglullabyz","coquette"},
		{3343523745,"CRISTIANH0S","emo"},
		{1732909132,"yfjdbnd","emo"},
		{7381458662,"bobrkurrrrrrrrr","emo"},
		{296735102,"alex1234650","emo"},
		{976122389,"missMissyFr","emo"},
		{3829020212,"7ixl_im","emo"},
		{2268784760,"Alicia20Pro30","emo"},
		{1885731161,"foxgalaksi","emo"},
		{3373711761,"cuganka_ud","emo"},
		{39793489,"Vulkarin","emo"},
		{1376361400,"IsThatLizzy","emo"},
		{1699799485,"Manarsd2007","emo"},
		{2787234712,"elena45003","emo"},
		{1548807701,"lairenitapro","preppy"},
		{2329935555,"atuamanu","preppy"},
		{3124711140,"Softiexxx_littleCut","preppy"},
		{1921046911,"XxxDunkin_lissyxxX","preppy"},
		{1386558950,"itzaiyahrose","preppy"},
		{2600281115,"iconicxlaylaa","preppy"},
		{2838495924,"PiizzaaHut","preppy"},
		{2628708091,"iIlergic","streetwear"},
		{1829236509,"cxXcandycaneeXxX","streetwear"},
		{2973774902,"1uhwoc","streetwear"},
		{131707077,"awsomejellyreallife1","streetwear"},
		{227375726,"oIivija","streetwear"},
		{240161943,"DariusStyle","y2k"},
		{1795053532,"awfulcurse","y2k"},
		{231744313,"Xbox20174","y2k"},
		{4965054537,"Khoalinh2o2","y2k"},
		{577865822,"DaTrueSin","y2k"},
		{597642309,"bullcool22","y2k"},
		{2451763728,"svlinaaaa","y2k"},
		{2776894348,"Zqueenthe3","y2k"},
	}
	-- Classic clothing pairs by creator, sourced from Marketplace. Bhub styling, not a ranking.
	local pairsByStyle={
		{"Y2K",12742522649,12742501413},{"Streetwear",139804037277723,98868724162649},
		{"Coquette",17049083453,17048863243},{"Preppy",6359544042,6359554658},
		{"Emo",9753918995,13487872615},{"Black",7916508544,7916510643},
		{"Y2K",18466900209,18186114553},{"Streetwear",123313092333809,16831481456},
		{"Coquette",16431578872,16429955921},{"Preppy",6925687103,6899348358},
		{"Emo",106186177824895,98046151441253},{"Black",122167332911193,71575988732450}
	}
	local function pairLook(style,a,b)
		local function asset(kind,id)
			return {kind=kind,id="asset:"..id,assetId=id,title=kind.." #"..id}
		end
		return {id="mix:"..a..":"..b,mix=true,art=thumbnail(asset("Shirt",a)),
			title=style.." · "..tostring(a):sub(-4),items={asset("Shirt",a),asset("Pants",b)}}
	end
	function shop.outfitFeed(group,key,filter)
		local cursor={IsFinished=false}
		local editor=game:GetService("AvatarEditorService")
		local streams={}
		local first=true
		local term=key:lower()
		-- Use the last body the player picked, falling back to the Robloxian 2.0 bundle.
		-- This is a related-bundle request, not the personalized Marketplace home feed.
		local relatedSeed=group==48 and term=="" and (shop.lastBody or 311)
		local function nextRows(i,kind)
			local feed=streams[i]
			if not feed then
				local params=shop.params(filter,key,1)
				if kind then params.AssetTypes={Enum.AvatarAssetType[kind]} end
				feed=editor:SearchCatalogAsync(params)
				streams[i]=feed
			elseif feed.IsFinished then return {}
			else feed:AdvanceToNextPageAsync() end
			return feed:GetCurrentPage()
		end
		local function match(s) return term=="" or s:lower():find(term,1,true) end
		function cursor:nextPage()
			local entries={}
			local function creator(id,name)
				id=tonumber(id)
				if id and id>0 and id~=player.UserId then
					table.insert(entries,{account=id,id="account:"..id,title="@"..(name or tostring(id)),community=true})
				end
			end
			if first then
				first=false
				if group==47 then
					for _,v in ipairs(creators) do
						if match(v[2]) or match(v[3]) then creator(v[1],v[2]) end
					end
				else
					for _,v in ipairs(pairsByStyle) do
						if match(v[1]) then table.insert(entries,pairLook(v[1],v[2],v[3])) end
					end
				end
				if #entries>0 then return entries end
			end
			if relatedSeed then
				local seed=relatedSeed
				relatedSeed=nil
				local ok,rows=pcall(function() return editor:GetRecommendedBundlesAsync(seed) end)
				if ok and type(rows)=="table" then
					for _,bundle in ipairs(rows) do
						local kind=tostring(bundle.BundleType):match("(%w+)$")
						if bundle.Id~=seed and (kind=="BodyParts" or kind=="1" or kind=="DynamicHeadAvatar") then
							for _,item in ipairs(bundle.Items or {}) do
								local id=tonumber(item.Id)
								if item.Type=="UserOutfit" and id and id>0 then
									entries[#entries+1]={id="outfit:"..id,outfit=id,directOutfit=true,
										title=bundle.Name or ("Outfit "..id)}
									break
								end
							end
						end
					end
				end
				-- Let fetch check the request token before starting another network call.
				return entries
			end
			if group==47 then
				for _,row in ipairs(nextRows(1)) do
					local id=tonumber(row.OutfitId or row.outfitId)
					local kind=tostring(row.ItemType or row.itemType):match("(%w+)$")
					if kind=="Outfit" or kind=="UserOutfit" then id=id or tonumber(row.Id or row.id) end
					if not id and kind=="Bundle" then
						for _,part in ipairs(row.BundledItems or row.bundledItems or {}) do
							if (part.Type or part.type)=="UserOutfit" then id=tonumber(part.Id or part.id) break end
						end
					end
					if id and id>0 then
						table.insert(entries,{id="outfit:"..id,outfit=id,directOutfit=true,title=row.Name or row.name or ("Outfit "..id)})
					end
					if tostring(row.CreatorType or row.creatorType):match("User$") then
						creator(row.CreatorTargetId or row.creatorTargetId,row.CreatorName or row.creatorName)
					end
				end
				self.IsFinished=streams[1].IsFinished
			else
				local tops=nextRows(1,"Shirt")
				local bottoms=nextRows(2,"Pants")
				local function ids(rows,kind)
					local list={}
					for _,r in ipairs(rows) do
						if shop.assetType(r.AssetType or r.AssetTypeId or r.assetType)==kind and tonumber(r.Id or r.id) then
							list[#list+1]=tonumber(r.Id or r.id)
						end
					end
					return list
				end
				local shirts,pants=ids(tops,"Shirt"),ids(bottoms,"Pants")
				if #shirts>0 then self.shirts=shirts end
				if #pants>0 then self.pants=pants end
				if self.shirts and self.pants then
					for i=1,math.max(#shirts,#pants) do
						entries[#entries+1]=pairLook(key~="" and key or "Mix",self.shirts[(i-1)%#self.shirts+1],self.pants[(i-1)%#self.pants+1])
					end
				end
				self.IsFinished=streams[1].IsFinished and streams[2].IsFinished
			end
			return entries
		end
		return cursor
	end
	function shop.randomStyle()
		local idx=math.random(math.max(1,#visible))
		if #visible==0 then status("Thử từ khóa khác hoặc đổi danh mục.") return end
		if visible[idx].id==selected.id then idx=idx%#visible+1 end
		selectEntry(visible[idx])
	end
end

-- Portable appearance data only. The code contains no names, script source or account credentials.
do
	local ids={"Shirt","Pants","GraphicTShirt","Face","Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg",
		"IdleAnimation","WalkAnimation","RunAnimation","JumpAnimation","FallAnimation","SwimAnimation","ClimbAnimation","MoodAnimation"}
	local scales={"HeightScale","WidthScale","DepthScale","BodyTypeScale","ProportionScale","HeadScale"}
	local colors={"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"}
	local function natural(x)
		local n=tonumber(x)
		assert(n and n>=0 and n<=9007199254740991 and n%1==0)
		return n
	end
	local function decimal(x,lo,hi)
		local n=tonumber(x)
		assert(n and n>=lo and n<=hi)
		return n
	end
	local function list(s,sep)
		local t={}
		if s=="" then return t end
		for bit in (s..sep):gmatch("([^"..sep.."]*)"..sep) do t[#t+1]=bit end
		return t
	end
	function shop.encode(look)
		local d=look.base
		local a,b,c,r,v={},{},{},{},{}
		for i,k in ipairs(ids) do a[i]=string.format("%.0f",d[k] or 0) end
		for i,k in ipairs(scales) do b[i]=tostring(d[k] or (i==4 or i==5) and 0 or 1) end
		for i,k in ipairs(colors) do c[i]=string.format("%06x",d[k] and glass.key(d[k]) or 0xffffff) end
		for _,acc in ipairs(d:GetAccessories(true)) do
			local kind=tostring(acc.AccessoryType):match("(%w+)$")
			r[#r+1]=table.concat({kind,string.format("%.0f",acc.AssetId),acc.IsLayered and (acc.Order or 1) or 0,acc.Puffiness or 0},":")
		end
		for _,e in ipairs(look.items) do
			v[#v+1]=e.kind..":"..string.format("%.0f",e.assetId or e.bundleId)
		end
		return table.concat({"BH17",table.concat(a,","),table.concat(b,","),table.concat(c,","),table.concat(r,","),table.concat(v,",")},"|")
	end
	function shop.decode(code,name,index,art)
		assert(type(code)=="string" and #code<=8192 and type(name)=="string" and #name<=160 and utf8.len(name))
		local parts=list(code:match("^%s*(.-)%s*$"),"|")
		assert(#parts==6 and parts[1]=="BH17")
		local a,b,c,r,v=list(parts[2],","),list(parts[3],","),list(parts[4],","),list(parts[5],","),list(parts[6],",")
		assert(#a==#ids and #b==#scales and #c==#colors and #r<=64 and #v<=64)
		local values,accessories,items={},{},{}
		for i,k in ipairs(ids) do values[k]=natural(a[i]) end
		for i,k in ipairs(scales) do values[k]=decimal(b[i],0,4) end
		for i,k in ipairs(colors) do
			assert(c[i]:match("^%x%x%x%x%x%x$"))
			values[k]=rgb(tonumber(c[i]:sub(1,2),16),tonumber(c[i]:sub(3,4),16),tonumber(c[i]:sub(5),16))
		end
		for _,part in ipairs(r) do
			local f=list(part,":")
			assert(#f==4 and f[1]:match("^%a+$"))
			local order=natural(f[3])
			local x={AccessoryType=assert(Enum.AccessoryType[f[1]]),AssetId=natural(f[2]),IsLayered=order>0}
			assert(x.AssetId>0 and order<=128)
			if order>0 then x.Order=order x.Puffiness=decimal(f[4],-2,2) end
			accessories[#accessories+1]=x
		end
		for _,part in ipairs(v) do
			local k,id=part:match("^(%a+):(%d+)$")
			id=natural(id)
			assert(shop.types[k] and id>0)
			local bundle=k=="Animations" or k=="Shoes" or k=="HeadPack"
			local entry={kind=k,id=(bundle and (k=="HeadPack" and "dynamichead" or k:lower()) or "asset")..":"..id,title=k.." #"..id}
			if bundle then entry.bundleId=id else entry.assetId=id end
			items[#items+1]=entry
		end
		local d=Instance.new("HumanoidDescription")
		local ok=pcall(function()
			for key,value in pairs(values) do d[key]=value end
			if #accessories>0 then d:SetAccessories(accessories,true) end
		end)
		if not ok then d:Destroy() error("Invalid outfit") end
		return {saved=true,custom=true,base=d,items=items,title=name,id="set:"..index,number=index}
	end
	shop.recent={}
	-- Independent of PlaceId. Never rewrite v17. Mirror committed revisions so that one
	-- interrupted write, an empty file or a failed JSON parse cannot wipe the closet.
	local id=tostring(player.UserId)
	local file="AvatarStudio-"..id
	local keys={file..".json",file..".backup.json","Bhub-v17-"..id..".json"}
	local available=type(readfile)=="function" and type(writefile)=="function"
	local http=available and game:GetService("HttpService")
	local rev,lastSlot,writing=0,1,false
	local blocked=false
	-- Game-specific overrides belong in local saves, not in shared outfit codes.
	local function packStyle(style)
		if not style then return end
		local data={r6=style.rigType==Enum.HumanoidRigType.R6,fabric=style.fabric,fittings={}}
		for key,fit in pairs(style.fittings or {}) do
			if fit and #key<=512 and fit.offset.GetComponents then
				local h,m=fit.head,fit.handle
				data.fittings[key]={h.X,h.Y,h.Z,m.X,m.Y,m.Z,fit.offset:GetComponents()}
			end
		end
		return data
	end
	local function unpackStyle(data)
		if type(data)~="table" then return end
		local style={fabric={},fittings={},rigType=data.r6 and Enum.HumanoidRigType.R6 or nil}
		if type(data.fabric)=="table" then
			for kind in pairs(classic) do
				local url=data.fabric[kind]
				if type(url)=="string" and #url<=512 and (url:match("^rbxassetid://%d+$")
					or url:match("^https?://www%.roblox%.com/asset/%?id=%d+$")
					or url:match("^https?://roblox%.com/asset/%?id=%d+$")) then style.fabric[kind]=url end
			end
		end
		if type(data.fittings)=="table" then
			for key,a in pairs(data.fittings) do
				if type(key)~="string" or #key>512 or type(a)~="table" or #a~=18 then continue end
				local valid=true
				for i=1,18 do
					local n=a[i]
					if type(n)~="number" or n~=n or math.abs(n)>(i<=9 and 100 or 1.001) then valid=false break end
				end
				if valid then
					local head=Vector3.new(a[1],a[2],a[3])
					local offset=CFrame.new(table.unpack(a,7,18))
					if offset.Position.Magnitude<=head.Magnitude*2 then
						style.fittings[key]={head=head,handle=Vector3.new(a[4],a[5],a[6]),offset=offset:Orthonormalize()}
					end
				end
			end
		end
		return style
	end
	local function copyPin(e)
		local a={title=e.title,pinOrder=type(e.pinOrder)=="number" and e.pinOrder or nil,quick=e.kind=="EmoteAnimation" and e.quick==true or nil}
		for _,k in ipairs({"kind","assetId","account","userId","username","bundleId","directOutfit","outfit","community","price","id","mix"}) do
			local v=e[k]
			if type(v)=="number" or type(v)=="string" or type(v)=="boolean" then a[k]=v end
		end
		if e.mix and e.items then
			a.top=e.items[1].assetId
			a.bottom=e.items[2].assetId
		end
		if e.snapshot then
			a.appearance=shop.encode({base=e.snapshot,items={}})
			a.style=packStyle(e)
		end
		return a
	end
	local function pin(a)
		assert(type(a)=="table" and type(a.title)=="string" and #a.title<=512 and utf8.len(a.title))
		local e=copyPin(a)
		assert(type(e.id)=="number" or type(e.id)=="string" and not e.id:match("^set:"))
		if e.kind then assert(shop.types[e.kind] and natural(e.assetId or e.bundleId)>0)
		elseif e.mix then
			e.items={}
			for i,k in ipairs({"Shirt","Pants"}) do
				local n=natural(i==1 and a.top or a.bottom)
				e.items[i]={title=k,kind=k,id="asset:"..n,assetId=n}
			end
			e.art=thumbnail(e.items[1])
		else assert(natural(e.account or e.userId or e.outfit or e.id)>0) end
		if a.appearance then
			e.snapshot=shop.decode(a.appearance,"",0).base
			local style=unpackStyle(a.style)
			if style then e.rigType,e.fabric,e.fittings=style.rigType,style.fabric,style.fittings end
		end
		return e
	end
	local function read(slot)
		if type(isfile)=="function" then
			local checked,exists=pcall(isfile,keys[slot])
			if checked and not exists then return end
		end
		local ok,raw=pcall(readfile,keys[slot])
		if not ok then
			if type(isfile)=="function" then
				local checked,exists=pcall(isfile,keys[slot])
				if not checked or exists then blocked=true end
			end
			return
		end
		local valid,data=pcall(function()
			local d=http:JSONDecode(raw)
			assert(d.v==(slot==3 and 17 or 18) and type(d.looks)=="table")
			if slot~=3 then
				assert(type(d.pins)=="table" and d.count==#d.looks+#d.pins and natural(d.rev)>0)
			end
			return d
		end)
		if valid then return data end
		blocked=true
	end
	local function payload()
		local data={v=18,rev=rev+1,autoLook=shop.autoLook,interval=shop.interval,visualOnly=shop.visualOnly,dark=glass.dark,english=glass.english,mode=glass.mode,
			opacity=glass.opacity or .115,size=glass.size or 1,looks={},pins={},recent=table.clone(shop.recent)}
		for _,look in pairs(pinned) do
			if look.saved and look.base then
				data.looks[#data.looks+1]={code=shop.encode(look),name=look.title,number=look.number,custom=look.custom==true,style=packStyle(look.source)}
			else
				data.pins[#data.pins+1]=copyPin(look)
			end
		end
		data.count=#data.looks+#data.pins
		return http:JSONEncode(data)
	end
	local function commit(slot,raw)
		writefile(keys[slot],raw)
		assert(readfile(keys[slot])==raw,"Unverified write")
	end
	function shop.persist()
		if not http or blocked or shop.restoring or writing then return false end
		writing=true
		local ok=pcall(function()
			local raw=payload()
			local slot=3-lastSlot
			commit(slot,raw)
			rev=rev+1
			lastSlot=slot
			-- Never touch the older copy until the new revision has been read back.
			pcall(commit,3-slot,raw)
		end)
		writing=false
		shop.disk=ok
		if shop.updateDisk then shop.updateDisk() end
		return ok
	end
	function shop.restore()
		shop.disk=false
		if not http then return end
		shop.restoring=true
		local a,b=read(1),read(2)
		local data=a
		if b and (not a or b.rev>a.rev) then data=b lastSlot=2 end
		if data then blocked=false rev=data.rev
		else data=read(3) end
		if data then
			for _,item in ipairs(data.looks) do
				local ok=pcall(function()
					local n=natural(item.number or shop.nextSave+1)
					assert(n>0 and not pinned["set:"..n])
					local look=shop.decode(item.code,item.name,n)
					look.source=unpackStyle(item.style)
					look.number=n
					look.custom=item.custom~=false
					shop.nextSave=math.max(shop.nextSave,n)
					pinned[look.id]=look
				end)
				if not ok then blocked=true end
			end
			for _,item in ipairs(type(data.pins)=="table" and data.pins or {}) do
				local ok,e=pcall(pin,item)
				if ok then pinned[e.id]=e shop.order=math.max(shop.order or 0,e.pinOrder or 0) else blocked=true end
			end
			for _,word in ipairs(type(data.recent)=="table" and data.recent or {}) do
				if type(word)=="string" and #word<=120 and #shop.recent<30 then table.insert(shop.recent,word) end
			end
			shop.autoLook=type(data.autoLook)=="string" and pinned[data.autoLook] and pinned[data.autoLook].saved and data.autoLook or nil
			shop.interval=table.find({30,60,180},data.interval) and data.interval or nil
			shop.visualOnly=data.visualOnly==true
			glass.mode=math.clamp(math.floor(tonumber(data.mode) or 1),1,4)
			glass.choose(data.dark==true,data.english==true)
			glass.size=math.clamp(tonumber(data.size) or 1,.8,1)
			glass.opacity=math.clamp(tonumber(data.opacity) or .115,.02,.29)
			glass.apply(glass.mode==2)
		end
		shop.restoring=false
		if not blocked then
			if rev==0 then shop.persist() else shop.disk=true end
		end
	end
end

function shop.autoWear(look)
	if closing or loading or not look or not player.Character or (preview and preview.savedKey==look.id) then return end
	local temp=table.clone(look)
	temp.transient=true
	wear(temp)
end
function shop.tickCycle(dt)
	if not shop.interval or closing or loading or panel.Visible or not player.Character then return end
	shop.elapsed=(shop.elapsed or 0)+dt
	if shop.elapsed<shop.interval then return end
	shop.elapsed=0
	local looks={}
	for _,v in pairs(pinned) do if v.saved then table.insert(looks,v) end end
	if #looks<2 then return end
	table.sort(looks,function(a,b) return a.number<b.number end)
	local index=1
	for i,v in ipairs(looks) do
		if preview and preview.savedKey==v.id then index=i%#looks+1 break end
	end
	local token=wearID
	task.defer(function()
		if not panel.Visible and shop.interval and wearID==token then shop.autoWear(looks[index]) end
	end)
end
function shop.extraOptions(sheet,pop,edit,cycle)
	local customize=sheet("Adjustments","Avatar")
	local auto=sheet("Rotation","Avatar")
	function shop.hideExtra() customize.Visible=false auto.Visible=false end
	local palette={rgb(255,226,199),rgb(241,194,155),rgb(202,145,103),rgb(152,99,71),rgb(88,55,42),rgb(248,218,74)}
	local chosen,values
	local rows={}
	for i,color in ipairs(palette) do
		local b=btn(customize,"Tone"..i,17+(i-1)*54,57,46,40,"",color)
		b.Activated:Connect(function()
			chosen=color
			for j=1,#palette do rows[j].Text=j==i and "✓" or "" end
		end)
		rows[i]=b
	end
	local specs={{"HeightScale","Chiều cao","Height",.9,1.05},{"WidthScale","Chiều rộng","Width",.7,1},{"HeadScale","Đầu","Head",.95,1}}
	local names={}
	local function update()
		for i,spec in ipairs(specs) do
			names[i].Text=(glass.english and spec[3] or spec[2]).."  ·  "..math.round(values[spec[1]]*100).."%"
		end
	end
	for i,spec in ipairs(specs) do
		local y=104+(i-1)*51
		names[i]=text(customize,"Dimension"..i,22,y,195,44,"",14)
		for _,sign in ipairs({-1,1}) do
			local b=btn(customize,spec[1]..(sign<0 and "Less" or "More"),sign<0 and 235 or 291,y,46,44,sign<0 and "−" or "+")
			b.Activated:Connect(function()
				values[spec[1]]=math.clamp(values[spec[1]]+sign*.05,spec[4],spec[5])
				update()
			end)
		end
	end
	local apply=btn(customize,"ApplyShape",16,268,322,44,"",accent)
	edit.Activated:Connect(function()
		if loading or not preview then return end
		chosen=nil
		for _,o in ipairs(rows) do o.Text="" end
		values={}
		for _,spec in ipairs(specs) do values[spec[1]]=preview.resolved[spec[1]] or 1 end
		apply.Text=glass.english and "Apply" or "Áp dụng"
		update()
		pop(customize)
	end)
	apply.Activated:Connect(function()
		if not preview or loading then return end
		local look=snapshot(preview,"adjusted:"..wearID,preview.entry.title)
		look.original=false
		for key,value in pairs(values) do look.base[key]=value end
		if chosen then
			for _,key in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do look.base[key.."Color"]=chosen end
			if look.source then look.source=table.clone(look.source) look.source.meshes=nil end
		end
		shop.dismiss()
		show(previousTab)
		wear(look)
	end)
	local first=btn(auto,"StartupLook",16,64,322,48,"")
	local period=btn(auto,"CycleTime",16,122,322,48,"")
	local title=text(auto,"AutoTitle",24,184,306,60,"",13,muted)
	title.TextWrapped=true
	local done=btn(auto,"ConfirmAuto",16,268,322,44,"",accent)
	local looks,index,rate
	local times={0,30,60,180}
	local function paint()
		local en=glass.english
		local off=en and "Off" or "Tắt"
		first.Text=(en and "On start · " or "Khi mở · ")..(looks[index] and looks[index].title or off)
		period.Text=(en and "Cycle · " or "Đổi bộ · ")..(rate==1 and off or times[rate].." s")
		title.Text=#looks==0 and (en and "Save an outfit first" or "Hãy lưu một bộ trước") or ""
		done.Text=en and "Done" or "Xong"
	end
	cycle.Activated:Connect(function()
		looks={}
		for _,v in pairs(pinned) do if v.saved then table.insert(looks,v) end end
		table.sort(looks,function(a,b) return a.number<b.number end)
		index=0
		for i,v in ipairs(looks) do if v.id==shop.autoLook then index=i end end
		rate=table.find(times,shop.interval or 0) or 1
		paint()
		pop(auto)
	end)
	first.Activated:Connect(function() index=(index+1)%(#looks+1) paint() end)
	period.Activated:Connect(function()
		if #looks<2 then title.Text=glass.english and "Save two outfits" or "Cần hai bộ đã lưu" return end
		rate=rate%#times+1
		paint()
	end)
	done.Activated:Connect(function()
		shop.autoLook=looks[index] and looks[index].id or nil
		shop.interval=rate>1 and times[rate] or nil
		shop.elapsed=0
		shop.persist()
		shop.dismiss()
	end)
end

function shop.mountMenus()
	-- All sheets reuse the same touch-blocking layer and local scale.
	local shade=rect(panel,"SheetLayer",0,0,1,1,rgb(20,19,28),30)
	shade.BackgroundTransparency=.32
	shade.Size=UDim2.fromScale(1,1)
	shade.Visible=false
	shade.Active=true
	shade.ZIndex=14
	local function sheet(name,titleText)
		local card=rect(shade,name,0,0,354,330,slate,26)
		glass.panel(card,0)
		card.Position=UDim2.new(.5,-177,.5,-165)
		card.Visible=false
		text(card,"Heading",18,14,266,38,titleText,18)
		local done=btn(card,"Close"..name,298,12,40,40,"",glass.white)
		glass.icon(done,"close",0,0)
		done.Activated:Connect(function() shop.dismiss() end)
		return card
	end
	local about=sheet("About","Avatar Studio 18.2")
	local codePanel=sheet("OutfitCode","Mã trang phục")
	local avatar=sheet("AvatarTools","Avatar")
	local prefs=sys
	local tools=btn(prefs,"AvatarOptions",0,0,130,40,"Avatar")
	local inspect=btn(avatar,"InspectLook",16,60,322,44,"")
	local revert=btn(avatar,"PreviousLook",16,112,157,44,"")
	local forward=btn(avatar,"ForwardLook",181,112,157,44,"")
	local edit=btn(avatar,"AdjustLook",16,216,157,44,"")
	local cycle=btn(avatar,"CycleLooks",181,216,157,44,"")
	local mode=btn(avatar,"RenderMode",16,164,322,44,"")
	local reapply=btn(avatar,"Reapply",16,268,322,44,"",accent)
	local lang=btn(prefs,"Scale",0,0,130,40,"")
	local opacity=btn(prefs,"Opacity",0,0,130,40,"")
	local changes=btn(prefs,"Changelog",0,0,270,40,"Avatar Studio v18  ·  Có gì mới?")
	local openCode=btn(footer,"Code",0,0,80,40,"Mã bộ",slate)
	openCode.TextSize=12
	local function inputField(name,y,prompt)
		local field=ui("TextBox",codePanel,{Name=name,Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,
			PlaceholderText=prompt,TextSize=13,TextColor3=ink,PlaceholderColor3=muted,BorderSizePixel=0,
			TextXAlignment=Enum.TextXAlignment.Left,BackgroundColor3=glass.white,ClipsDescendants=true},15)
		ui("UIPadding",field,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
		return place(field,16,y,322,42)
	end
	local nameBox=inputField("LookName",62,"Tên bộ đồ")
	local codeBox=inputField("ShareCode",114,"BH17|")
	local hint=text(codePanel,"StorageNote",18,159,318,50,"",12,muted)
	hint.TextWrapped=true
	hint.Font=Enum.Font.Gotham
	local rename=btn(codePanel,"Rename",16,214,157,42,"Đổi tên")
	local import=btn(codePanel,"Import",181,214,157,42,"Nhập bộ",accent)
	local export=btn(codePanel,"SelectCode",16,266,322,44,"Chọn mã để sao chép")
	local deleteLook=btn(codePanel,"DeleteLook",257,266,81,44,"Xóa",rgb(255,239,239))
	glass.paint(deleteLook,"TextColor3",red)
	deleteLook.TextSize=12
	local focus,armed
	local suggestions=rect(right,"Suggestions",0,92,300,210,slate,18)
	glass.panel(suggestions,0)
	suggestions.ZIndex=6
	suggestions.Visible=false
	suggestions.Active=true
	local listTitle=text(suggestions,"SuggestionsTitle",14,2,224,36,"Gợi ý",12,muted)
	local remove=btn(suggestions,"ClearRecent",0,0,72,32,"Xóa",tile)
	remove.TextSize=12
	local closeList=btn(suggestions,"CloseSuggestions",0,0,34,32,"",tile)
	glass.icon(closeList,"close",0,0)
	local suggested,words={},{}
	local function closeSuggestions()
		suggestions.Visible=false
		shop.typing=false
	end
	function shop.dismiss()
		if shop.releaseName then shop.releaseName() end
		closeSuggestions()
		shade.Visible=false
		about.Visible=false
		avatar.Visible=false
		if shop.hideExtra then shop.hideExtra() end
		codePanel.Visible=false
	end
	local function pop(card)
		shop.dismiss()
		card.Visible=true
		shade.Visible=true
	end
	local function labels()
		local en=glass.english
		tools.Text="Avatar"
		inspect.Text=en and "View in Roblox" or "Xem trong Roblox"
		revert.Text=en and "Previous look" or "Bộ trước"
		revert.Active=#shop.past>0
		revert.TextTransparency=#shop.past>0 and 0 or .55
		forward.Text=en and "Next look" or "Bộ sau"
		forward.Active=#shop.future>0
		forward.TextTransparency=#shop.future>0 and 0 or .55
		edit.Text=en and "Customize" or "Tùy chỉnh"
		cycle.Text=en and "Auto wear" or "Tự mặc"
		mode.Text=shop.visualOnly and (en and "Display · Visual only" or "Hiển thị · Mẫu riêng") or (en and "Display · Auto" or "Hiển thị · Tự động")
		reapply.Text=en and "Reapply" or "Mặc lại"
		reapply.Active=preview~=nil
		reapply.TextTransparency=preview and 0 or .55
	end
	tools.Activated:Connect(function() labels() pop(avatar) end)
	mode.Activated:Connect(function()
		shop.visualOnly=not shop.visualOnly
		shop.denied=nil
		labels()
		shop.persist()
	end)
	inspect.Activated:Connect(function()
		if closing or loading then return end
		local d
		local ok=pcall(function()
			d=preview and preview.resolved:Clone() or player.Character:FindFirstChildOfClass("Humanoid"):GetAppliedDescription()
			game:GetService("GuiService"):InspectPlayerFromHumanoidDescription(d,player.DisplayName or player.Name)
		end)
		if d then d:Destroy() end
		if ok then fold() else inspect.Text=glass.english and "Unavailable" or "Chưa hỗ trợ" end
	end)
	local function restore(stack,other)
		if closing or loading or (stack and #stack==0) or (not stack and not preview) then return end
		local before=preview
		local current
		if before then
			current=snapshot(before,"retry",before.entry.title)
			current.restoreEntry,current.restoreKey=before.entry,before.savedKey
			current.transient=true
		end
		local look=stack and stack[#stack] or current
		shop.dismiss()
		show(previousTab)
		wear(look)
		if stack and preview and preview~=before and stack[#stack]==look then
			table.remove(stack)
			look.base:Destroy()
			if current then shop.pushLook(other,current) end
		elseif current then current.base:Destroy() end
	end
	revert.Activated:Connect(function() restore(shop.past,shop.future) end)
	forward.Activated:Connect(function() restore(shop.future,shop.past) end)
	reapply.Activated:Connect(function() restore() end)
	shop.extraOptions(sheet,pop,edit,cycle)
	local naming=sheet	local naming=sheet("SaveLook","Đặt tên bộ đồ")
	local outfitName=ui("TextBox",naming,{Name="OutfitName",Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,
		PlaceholderText="Tên bộ đồ",TextSize=14,TextColor3=ink,PlaceholderColor3=muted,BorderSizePixel=0,
		BackgroundColor3=glass.white,ClipsDescendants=true},17)
	place(outfitName,16,217,322,42)
	local confirm=btn(naming,"ConfirmSave",16,270,322,44,"Lưu bộ",accent)
	local pending,editing
	function shop.layoutName()
		place(outfitName,16,editing and 58 or 217,322,42)
		place(confirm,16,editing and 110 or 270,322,44)
		place(shop.selfView,75,editing and 162 or 54,204,154)
	end
	function shop.releaseName()
		editing=false
		naming.Visible=false
		if shop.selfView.Parent==naming then
			shop.selfView.Parent=hero
			shop.heroLayout()
		end
		pending=nil
	end
	function shop.nameOutfit()
		pop(naming)
		pending=preview
		outfitName.PlaceholderText=glass.translate("Tên bộ đồ")
		outfitName.Text=glass.translate("Bộ "..(shop.nextSave+1))
		glass.say(confirm,"Lưu bộ")
		shop.selfView.Parent=naming
		shop.layoutName()
	end
	local function focusName(on)
		if not pending or not naming.Visible then return end
		editing=on
		shop.layoutName()
	end
	outfitName.Focused:Connect(function() focusName(true) end)
	outfitName.FocusLost:Connect(function() focusName(false) end)
	local committing=false
	confirm.Activated:Connect(function()
		if committing or not pending or pending~=preview or closing then return end
		local name=outfitName.Text:match("^%s*(.-)%s*$")
		if not utf8.len(name) or utf8.len(name)>32 or name:find("%c") or name=="" then
			glass.say(confirm,"Tên cần từ 1 đến 32 ký tự.")
			return
		end
		committing=true
		local look=snapshot(preview,"set:"..(shop.nextSave+1),name)
		look.custom=true
		glass.say(confirm,"Đang lưu")
		if shop.storeLook(look) then
			if preview then preview.savedKey=look.id end
			refresh()
		else
			look.base:Destroy()
			glass.say(confirm,"Chưa lưu")
		end
		committing=false
	end)

	local function scaleLabel()
		panel.BackgroundTransparency=glass.opacity or .115
		lang.Text=(glass.english and "Size " or "Cỡ ")..math.round((glass.size or 1)*100).."%"
		opacity.Text=(glass.english and "Glass " or "Độ trong ")..math.round(panel.BackgroundTransparency*100).."%"
		changes.Text=glass.english and "What’s new?" or "Có gì mới?"
	end
	shop.scaleLabel=scaleLabel
	local function step(value,values)
		for i,v in ipairs(values) do if math.abs(value-v)<.001 then return values[i%#values+1] end end
		return values[1]
	end
	lang.Activated:Connect(function()
		glass.size=step(glass.size or 1,{1,.95,.90,.85,.80})
		shop.resize()
		scaleLabel()
		shop.persist()
	end)
	opacity.Activated:Connect(function()
		glass.opacity=step(glass.opacity or .115,{.115,.20,.29,.02})
		scaleLabel()
		shop.persist()
	end)
	local renderNote
	local labels={
		{"Avatar Studio  ·  by beck","Phòng thử thời trang cá nhân cho Roblox."},
		{"v18  ·  Tủ đồ","Xem toàn thân, lưu bản phối và mặc lại từ Tủ đồ."},
		{"v16  ·  Giao diện","Giao diện sáng và tối. Tiếng Việt và English."},
		{"Hiển thị nhân vật",""}
	}
	for i,pair in ipairs(labels) do
		local y=59+(i-1)*65
		text(about,"Update"..i,18,y,316,20,pair[1],14)
		local detailLabel=text(about,"Note"..i,18,y+20,316,38,pair[2],12,muted)
		detailLabel.TextWrapped=true
		detailLabel.TextYAlignment=Enum.TextYAlignment.Top
		detailLabel.Font=Enum.Font.Gotham
		if i==4 then renderNote=detailLabel end
	end
	function shop.openAbout()
		local p=preview
		local label=glass.english and "Original" or "Nhân vật gốc"
		if p and p.fit and p.meshCount then label=(glass.english and "Local · Mesh" or "Trực tiếp · Lưới").." × "..p.meshCount
		elseif p and p.fit then label=glass.english and "Local · Character" or "Trực tiếp · Nhân vật"
		elseif p and p.applied then label=glass.english and "Direct · Humanoid" or "Trực tiếp · Humanoid"
		elseif p and p.native then label=glass.english and "Direct clothing" or "Trang phục trực tiếp"
		elseif p and p.present then label=glass.english and "Scene lighting" or "Ánh sáng trong game"
		elseif p then label=glass.english and "Fallback · Viewport" or "Dự phòng · Viewport" end
		if p and not p.native and not shop.visualOnly and shop.denied and shop.denied.Parent==p.char then
			label=label..(glass.english and " · Direct mode unavailable" or " · Không hỗ trợ mặc trực tiếp")
		end
		local cause=p and (p.fallback or p.lastFallback)
		if cause then label=label.."\n"..cause:gsub("^.-:%d+: ","") end
		renderNote.Text=label
		pop(about)
		shop.persist()
	end
	changes.Activated:Connect(shop.openAbout)
	function shop.openCode(look)
		pop(codePanel)
		focus=look and look.saved and pinned[look.id] or nil
		rename.Visible=focus~=nil and shop.disk
		armed=nil
		deleteLook.Visible=rename.Visible
		glass.say(deleteLook,"Xóa")
		place(export,16,266,rename.Visible and 232 or 322,44)
		export.TextSize=13
		glass.say(import,shop.disk and "Nhập bộ" or "Mặc ngay")
		nameBox.PlaceholderText=glass.translate("Tên bộ đồ")
		nameBox.Text=focus and focus.title or ""
		codeBox.Text=""
		place(import,rename.Visible and 181 or 16,214,rename.Visible and 157 or 322,42)
		glass.say(hint,shop.disk and "Lưu trên thiết bị. Dán mã để nhập một bộ mới." or "Giữ mã để mặc lại.")
		local data=focus or preview
		if data then
			local ok,encoded=pcall(shop.encode,data)
			if ok then codeBox.Text=encoded else glass.say(hint,"Không thể tạo mã cho bộ này.") end
		end
	end
	openCode.Activated:Connect(function() shop.openCode(selected) end)
	deleteLook.Activated:Connect(function()
		if not focus or not pinned[focus.id] then return end
		if armed~=focus then armed=focus glass.say(deleteLook,"Xóa bộ?") return end
		pinned[focus.id]=nil
		if not shop.persist() then
			pinned[focus.id]=focus
			glass.say(deleteLook,"Thử lại")
			return
		end
		for i=#history,1,-1 do if history[i].id==focus.id then table.remove(history,i) end end
		shop.dismiss()
		shop.collection()
	end)
	local function validName()
		local name=nameBox.Text:match("^%s*(.-)%s*$")
		if not utf8.len(name) or utf8.len(name)>32 or name:find("%c") then return nil end
		return name
	end
	rename.Activated:Connect(function()
		local name=validName()
		if not name or name=="" or not focus then glass.say(hint,"Tên cần từ 1 đến 32 ký tự.") return end
		local old,wasCustom=focus.title,focus.custom
		focus.title=name
		focus.custom=true
		if not shop.persist() then
			focus.title,focus.custom=old,wasCustom
			glass.say(hint,"Chưa lưu")
			return
		end
		shop.dismiss()
		if tab=="picks" and shelf==2 then shop.collection() else refresh() end
		status("Đã đổi tên.")
	end)
	import.Activated:Connect(function()
		local name=validName()
		if not name then glass.say(hint,"Tên cần từ 1 đến 32 ký tự.") return end
		local idx=shop.nextSave+1
		local ok,item=pcall(shop.decode,codeBox.Text,name~="" and name or ("Look "..idx),idx)
		if not ok then glass.say(hint,"Mã không hợp lệ. Hãy dán đủ mã BH17.") return end
		if shop.disk then
			if not shop.storeLook(item) then item.base:Destroy() glass.say(hint,"Chưa lưu") end
		else
			shop.dismiss()
			item.transient=true
			wear(item)
		end
	end)
	export.Activated:Connect(function()
		if codeBox.Text=="" then glass.say(hint,"Mặc hoặc chọn một bộ đã lưu trước.") return end
		codeBox:CaptureFocus()
		codeBox.CursorPosition=#codeBox.Text+1
		codeBox.SelectionStart=1
		glass.say(hint,"Chọn Sao chép trên bàn phím.")
	end)
	function shop.remember(word)
		closeSuggestions()
		word=word:match("^%s*(.-)%s*$")
		if word=="" or #word>120 then return end
		for i,old in ipairs(shop.recent) do
			if old==word then table.remove(shop.recent,i) break end
		end
		table.insert(shop.recent,1,word)
		shop.recent[31]=nil
		shop.persist()
	end
	local defaults={"Y2K","Streetwear","Coquette","Preppy","Emo","Black","áo hoodie","quần jean","tóc đen","animation","emote"}
	local function suggest()
		if not shop.typing or tab~="catalog" then return end
		local q=input.Text:lower()
		words={}
		local used={}
		local function offer(word)
			if #words<4 and not used[word] and word:lower():find(q,1,true) then
				words[#words+1]=word
				used[word]=true
			end
		end
		for _,word in ipairs(shop.recent) do offer(word) end
		for _,word in ipairs(defaults) do offer(word) end
		for _,g in ipairs(shop.groups) do offer(glass.translate(g[1])) end
		for i=1,math.min(24,#visible) do
			if #words>=4 then break end
			offer(visible[i].title)
		end
		glass.say(listTitle,q=="" and #shop.recent>0 and "Gần đây & gợi ý" or "Gợi ý")
		remove.Visible=#shop.recent>0
		for i,row in ipairs(suggested) do
			row.Visible=words[i]~=nil
			row.Text=words[i] or ""
		end
		suggestions.Visible=#words>0
		suggestions.Size=UDim2.fromOffset(shop.width,46+#words*41)
	end
	for i=1,4 do
		local b=btn(suggestions,"Suggestion"..i,8,39+(i-1)*41,300,37,"",tile)
		b.TextSize=13
		suggested[i]=b
		b.Activated:Connect(function()
			if not words[i] then return end
			closeSuggestions()
			input.Text=words[i]
			shop.syncField()
			doSearch()
		end)
	end
	remove.Activated:Connect(function() shop.recent={} shop.persist() suggest() end)
	closeList.Activated:Connect(closeSuggestions)
	input.Focused:Connect(function() shop.typing=true suggest() end)
	input.FocusLost:Connect(function(enter)
		if enter then closeSuggestions()
		elseif task.cancel then
			task.delay(.28,function()
				if not closing and not input:IsFocused() then closeSuggestions() end
			end)
		end
	end)
	shop.suggest=suggest
	shop.hideSuggestions=closeSuggestions
	function shop.footerLayout(w)
		local compact=w<500
		local size=compact and 66 or 86
		local rightX=w-120
		local leftX=rightX-size-8
		place(undo,rightX,0,88,40)
		if saveSet.Visible then
			place(saveSet,leftX,0,size,40)
			saveSet.TextSize=compact and 12 or 13
			leftX=leftX-size-8
		end
		place(openCode,leftX,0,size,40)
		openCode.Visible=wardrobe.Visible and (not shop.disk or tab=="picks")
		if not openCode.Visible then leftX=leftX+size+8 end
		glass.say(openCode,selected.saved and "Tên & mã" or "Mã bộ")
		if shop.tray.Visible then
			place(shop.tray,0,0,leftX-5,40)
			shop.layerWidth=leftX-5
			shop.placeLayers(shop.layerWidth)
		end
		place(message,14,0,(wardrobe.Visible and leftX or rightX)-21,40)
	end
	function shop.updateDisk()
		saveSet.Visible=shop.disk==true and preview~=nil and not pinned[preview.savedKey] and not loading and wardrobe.Visible
		shop.footerLayout(shop.panelWidth)
	end
	function shop.fitExtra(w,h,rw)
		local cw=math.min(w-32,552)-36
		place(lang,0,99,(cw-8)/2,40)
		place(opacity,(cw+8)/2,99,(cw-8)/2,40)
		place(tools,0,146,(cw-8)/2,42)
		place(changes,(cw+8)/2,146,(cw-8)/2,42)
		place(closeList,rw-42,4,34,32)
		place(remove,rw-124,4,74,32)
		for i,b in ipairs(suggested) do place(b,8,39+(i-1)*41,rw-16,37) end
		if shop.typing then suggest() end
		shop.footerLayout(w)
	end
	shop.resize()
	scaleLabel()
end
shop.mountMenus()

function glass.openStudio()
	if panel.Visible then return end
	drag=nil
	glass.stopDock()
	panel.Visible=true
	opener.Visible=false
	glass.depth(true)
	if glass.reopen then glass.reopen() end
	task.defer(function() if panel.Visible and not closing then glass.repaint() end end)
end

function shop.mountMotion()
	local function tween(o,seconds,goal)
		if not TweenInfo or glass.light then
			for k,v in pairs(goal) do o[k]=v end
			return
		end
		local animation=game:GetService("TweenService"):Create(o,TweenInfo.new(seconds,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),goal)
		animation:Play()
		return animation
	end
	local function press(b)
		local k=ui("UIScale",b,{Name="TouchScale",Scale=1})
		local effect
		b.AutoButtonColor=false
		b.Activated:Connect(function()
			if glass.light then return end
			if effect then effect:Cancel() end
			k.Scale=.978
			effect=tween(k,.19,{Scale=1})
		end)
	end
	for _,b in ipairs({wearButton,shuffle,saveSet,favorite,search,glass.quickLang,glass.quickTheme,settings,graphics,shop.inspect,undo,shop.worn}) do press(b) end
	for _,card in ipairs(cards) do press(card.button) end
	local sheen,refraction,reflection
	function glass.shimmer(opening)
		if refraction then refraction:Cancel() refraction=nil end
		if reflection then reflection:Cancel() reflection=nil end
		if glass.rimLight then
			glass.rimLight.Offset=Vector2.new(0,0)
			if not glass.light and (opening==true or glass.ultra) then
				glass.rimLight.Offset=Vector2.new(-.55,-.16)
				reflection=tween(glass.rimLight,.61,{Offset=Vector2.new(0,0)})
			end
		end
		if glass.lens then
			glass.lens.Offset=Vector2.new(0,0)
			if not glass.light and (opening==true or glass.ultra) then
				glass.lens.Offset=Vector2.new(-.16,-.075)
				refraction=tween(glass.lens,glass.ultra and .65 or .42,{Offset=Vector2.new(0,0)})
			end
		end
		if sheen then sheen:Cancel() sheen=nil end
		glass.glint.Rotation=83
		glass.glint.Offset=Vector2.new(0,0)
		if glass.light then return end
		glass.glint.Rotation=24
		glass.glint.Offset=Vector2.new(-.36,0)
		sheen=tween(glass.glint,glass.ultra and .52 or .32,{Rotation=83,Offset=Vector2.new(0,0)})
	end
	for _,b in ipairs(nav) do b.AutoButtonColor=false b.Activated:Connect(glass.shimmer) end
	function glass.reopen()
		if glass.light then return end
		glass.shimmer(true)
		if glass.openTween then glass.openTween:Cancel() end
		local goal=glass.baseScale or scale.Scale
		scale.Scale=goal*.976
		glass.openTween=tween(scale,.21,{Scale=goal})
	end
	-- Keep compositing temporary and bounded. Tab navigation and play have no per-frame UI effects.
	if glass.light or not task.cancel then return end
	local splash=ui("CanvasGroup",panel,{Name="Welcome",BackgroundColor3=slate,BackgroundTransparency=0,
		BorderSizePixel=0,Size=UDim2.fromScale(1,1),Active=true,ZIndex=25,GroupTransparency=0},30)
	local badge=ui("CanvasGroup",splash,{Name="StudioSeal",BackgroundTransparency=1,
		Size=UDim2.fromOffset(130,100),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,-21),GroupTransparency=1})
	local rise=ui("UIScale",badge,{Name="IntroScale",Scale=.94})
	glass.bx(badge,130,100,true)
	glass.inkLogo()
	local heading=text(splash,"BrandTitle",0,0,282,32,"Avatar Studio",23)
	local tag=text(splash,"IntroText",0,0,282,22,"by beck",13,muted)
	heading.TextXAlignment=Enum.TextXAlignment.Center
	tag.TextXAlignment=Enum.TextXAlignment.Center
	tag.Font=Enum.Font.GothamMedium
	heading.Position=UDim2.new(.5,-141,.5,32)
	tag.Position=UDim2.new(.5,-141,.5,63)
	heading.TextTransparency=1
	tag.TextTransparency=1
	local done=false
	local function finish()
		if done or closing then return end
		done=true
		splash.Visible=false
		glass.releaseLogo()
		splash:Destroy()
	end
	splash.InputBegan:Connect(function(e)
		if e.UserInputType==touch or e.UserInputType==mouse then finish() end
	end)
	tween(badge,.34,{GroupTransparency=0,Position=UDim2.new(.5,0,.5,-28)})
	tween(rise,.46,{Scale=1})
	task.delay(.10,function()
		if done or closing then return end
		tween(heading,.31,{TextTransparency=0,Position=UDim2.new(.5,-141,.5,26)})
		tween(tag,.36,{TextTransparency=0,Position=UDim2.new(.5,-141,.5,56)})
	end)
	task.delay(.57,function()
		if not closing and not done then tween(splash,.25,{GroupTransparency=1}) end
	end)
	task.delay(.84,finish)
end
shop.mountMotion()

-- First paint and BX input are independent of disk and remote catalog latency.
show("catalog")
beginFeed()
local function initialRows()
	local page=shop.localPages(1,"",category)
	addRows(page:GetCurrentPage())
	if #results>0 then
		selected=results[1]
		render(results,true)
	end
	local initial=request
	task.defer(function()
		if closing then return end
		shop.restore()
		if closing then return end
		shop.syncWheel()
		shop.resize()
		shop.scaleLabel()
		if shop.autoLook and wearID==0 and player.Character then shop.autoWear(pinned[shop.autoLook]) end
		if tab=="picks" then shop.collection() else refresh() end
	end)
	task.defer(function()
		if closing or request~=initial or tab~="catalog" or busy then return end
		-- Keep the local cards interactive while the remote first page is in flight.
		fetch(false,true)
	end)
end
status("Chọn một món hoặc thử Ngẫu nhiên.")
initialRows()
local function configureGraphics()
	-- One property per instance. Never touch collisions, terrain geometry, avatars or materials.
	local off={"Enabled",false}
	local rules={
		Lighting={"GlobalShadows",false}, Terrain={"WaterReflectance",0},
		PointLight={"Shadows",false},SpotLight={"Shadows",false},SurfaceLight={"Shadows",false},
		ParticleEmitter=off,Fire=off,Smoke=off,Sparkles=off,Trail=off,Clouds=off,
		SunRaysEffect=off,DepthOfFieldEffect=off,BloomEffect=off,BlurEffect=off,
		Texture={"Transparency",1}
	}
	local foliage={"LocalTransparencyModifier",1}
	local names={grass=true,leaves=true,foliage=true,fern=true,shrub=true,bush=true,
		pebble=true,pebbles=true,flowers=true,weed=true,grasspatch=true}
	local function ruleFor(obj)
		local rule=rules[obj.ClassName]
		if rule then
			local group=(rule==off or obj.ClassName=="Terrain") and 2 or (rule[1]=="Transparency" and 3 or 1)
			if options[group].on then return rule end
			return nil
		end
		if not options[3].on then return nil end
		if (obj.ClassName=="MeshPart" or obj.ClassName=="Part") and obj.Anchored
		   and not obj.CanCollide and obj.Transparency<1 and obj.Size.Magnitude<16
		   and names[string.lower(obj.Name)] and not obj:FindFirstAncestorOfClass("Accessory") then
			local model=obj:FindFirstAncestorOfClass("Model")
			if not (model and model:FindFirstChildOfClass("Humanoid")) then return foliage end
		end
	end
	local saved,events,queue,first,last={},{},{},1,0
	local active,scan,restoreCursor,worker,restart
	local count,frames,seconds,fps=0,0,0,"-"
	local function label()
		if active then
			glass.say(toggle,scan and "Đang quét  ·  Chạm để tắt" or "Tắt giảm tải")
		elseif count>0 then
			glass.say(toggle,restart and "Đang áp dụng lựa chọn…" or "Đang khôi phục…")
		else
			glass.say(toggle,"Bật giảm tải")
		end
		glass.say(badge,fps.." FPS")
		glass.say(section,gfx.Visible and ("Giảm lag · "..fps.." FPS") or "Chụp ảnh & cài đặt")
		glass.say(stats,count.." hiệu ứng và chi tiết đã giảm")
		local low=type(fps)=="number" and fps<30
		glass.paint(badge,"TextColor3",low and red or mint)
		glass.paint(badge,"BackgroundColor3",low and rgb(255,234,234) or rgb(232,245,237))
		glass.paint(toggle,"BackgroundColor3",active and slate or accent)
		glass.paint(toggle,"TextColor3",active and ink or glass.white)
	end
	local function apply(obj)
		if saved[obj]~=nil or not obj.Parent then return end
		local r=ruleFor(obj)
		if not r then return end
		local node=obj.Parent
		while node and node~=workspace and node~=lighting and typeof(node)=="Instance" do
			if node:IsA("Accessory") or (node:IsA("Model") and node:FindFirstChildOfClass("Humanoid")) then return end
			node=node.Parent
		end
		if player.Character and obj:IsDescendantOf(player.Character) then return end
		if obj~=lighting and not obj:IsDescendantOf(workspace) and not obj:IsDescendantOf(lighting) then return end
		local old=obj[r[1]]
		if old==nil or old==r[2] then return end
		obj[r[1]]=r[2]
		saved[obj]=old
		count=count+1
	end
	local function restore(obj)
		local old=saved[obj]
		if old==nil then return end
		saved[obj]=nil
		count=count-1
		local r=rules[obj.ClassName] or foliage
		if obj[r[1]]==r[2] then obj[r[1]]=old end
	end
	local function walk(root)
		local stack={{root}}
		while #stack>0 do
			local group=stack[#stack]
			local obj=group[#group]
			group[#group]=nil
			if #group==0 then stack[#stack]=nil end
			pcall(apply,obj)
			local children=obj:GetChildren()
			if #children>0 then stack[#stack+1]=children end
			coroutine.yield()
		end
	end
	local function added(obj)
		if not active then return end
		local class=obj.ClassName
		if not rules[class] and not ((class=="MeshPart" or class=="Part") and names[string.lower(obj.Name)]) then return end
		if last-first>=4095 then return end
		last=last+1
		queue[last]=obj
	end
	local function removed(obj)
		if saved[obj]~=nil then pcall(restore,obj) end
	end
	local function start()
		active=true
		restoreCursor=nil
		for _,root in ipairs({lighting,workspace}) do
			events[#events+1]=root.DescendantAdded:Connect(added)
			events[#events+1]=root.DescendantRemoving:Connect(removed)
		end
		scan=coroutine.create(function() walk(lighting) walk(workspace) end)
		label()
	end
	local function stop()
		active=false
		for _,c in ipairs(events) do c:Disconnect() end
		events,queue,first,last,scan={},{},1,0,nil
		label()
	end
	local function finish()
		if finished then return end
		if shop.slide then shop.slide:Cancel() shop.slide=nil end
		for _,state in ipairs({shop.categoryGlass,shop.shelfGlass}) do
			if state.move then state.move:Cancel() end
		end
		finished,closing=true,true
		shop.restoreWheel()
		shop.emptyLooks(shop.past)
		shop.emptyLooks(shop.future)
		shop.suspend()
		worker:Disconnect()
		glass.stopDock()
		moved:Disconnect()
		ended:Disconnect()
		blurred:Disconnect()
		respawn:Disconnect()
		returned:Disconnect()
		for _,connection in ipairs(shop.portraitEvents) do connection:Disconnect() end
		joined:Disconnect()
		left:Disconnect()
		clearPreview()
		stop()
		for obj in pairs(saved) do pcall(restore,obj) end
	end
	for _,option in ipairs(options) do
		local v=option
		v.button.Activated:Connect(function()
			if closing then return end
			v.on=not v.on
			highlight(v.button,v.on)
			if active then
				stop()
				if count==0 then start() else restart=true label() end
			end
		end)
	end
	worker=run.Heartbeat:Connect(function(dt)
		shop.tickCycle(dt)
		frames,seconds=frames+1,seconds+dt
		if seconds>=1 then
			fps=math.floor(frames/seconds+0.5)
			glass.sample(fps)
			frames,seconds=0,0
			label()
		end
		if active and not scan and first>last then return end
		if not active and count==0 and not closing then return end
		-- Soft budget. A single engine call can take longer on a very large folder.
		local deadline=os.clock()+(dt>1/30 and 0.00045 or 0.00085)
		for i=1,96 do
			if not active then
				if count>0 then
					local obj=next(saved,restoreCursor)
					restoreCursor=obj
					if obj then pcall(restore,obj) end
				end
				if count==0 then
					saved,restoreCursor={},nil
					label()
					if closing then finish() gui:Destroy()
					elseif restart then restart=false start() end
					return
				end
			elseif scan and (first>last or i%2==1) then
				local ok,err=coroutine.resume(scan)
				if not ok then warn(err) end
				if coroutine.status(scan)=="dead" then scan=nil label() end
			elseif first<=last then
				local obj=queue[first]
				queue[first]=nil
				first=first+1
				if first>last then first,last=1,0 end
				pcall(apply,obj)
			else break end
			if os.clock()>=deadline then break end
		end
	end)
	toggle.Activated:Connect(function()
		if closing then return end
		if active then stop() elseif count==0 then start() else restart=not restart label() end
	end)
	close.Activated:Connect(function()
		if closing then return end
		closing=true
		gui.Enabled=false
		clearPreview()
		stop()
	end)
	gui.Destroying:Connect(finish)
	label()
end
configureGraphics()
