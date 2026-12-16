-- Bhub • Local avatar studio for Roblox. UI, appearance and graphics are client-only.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local parent=player:WaitForChild("PlayerGui")
local lighting=game:GetService("Lighting")
local run=game:GetService("RunService")
if parent:FindFirstChild("MobileFPSPanel") then
    warn("Hãy đóng MobileFPS / Bhub trước khi mở lại.")
    return
end
local rgb=Color3.fromRGB
local bg,slate,tile,ink,muted=rgb(15,16,26),rgb(26,28,42),rgb(38,41,60),rgb(249,248,255),rgb(184,187,210)
local accent,lilac,mint,red=rgb(112,78,238),rgb(203,188,255),rgb(104,235,198),rgb(255,153,156)
local function ui(kind,owner,props,radius)
    local obj=Instance.new(kind)
    for k,v in pairs(props) do obj[k]=v end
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
local function text(owner,id,x,y,w,h,str,size,color,button)
    local o=ui(button and "TextButton" or "TextLabel",owner,{
        Name=id,BackgroundColor3=button or tile,BackgroundTransparency=button and 0 or 1,
        BorderSizePixel=0,Text=str,TextColor3=color or ink,Font=Enum.Font.GothamBold,
        TextSize=size,TextTruncate=Enum.TextTruncate.AtEnd,
        TextXAlignment=button and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    },button and 10 or nil)
    return place(o,x,y,w,h)
end
local function btn(owner,id,x,y,w,h,str,color)
    return text(owner,id,x,y,w,h,str,14,ink,color or tile)
end
local function pic(owner,id,x,y,w,h)
    return place(ui("ImageLabel",owner,{Name=id,BackgroundTransparency=1,Image="",
        ScaleType=Enum.ScaleType.Fit}),x,y,w,h)
end
local function highlight(b,on)
    b.BackgroundColor3=on and accent or tile
    b.TextColor3=on and ink or muted
end
local gui=ui("ScreenGui",parent,{Name="MobileFPSPanel",ResetOnSpawn=false,DisplayOrder=25,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local panel=rect(gui,"Wardrobe",0,0,628,364,bg,21)
panel.Active=true
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
stroke(panel,rgb(64,65,91))
local scale=ui("UIScale",panel,{Scale=1})
local inputService=game:GetService("UserInputService")
local opener=ui("TextButton",gui,{Name="Open",Text="",TextSize=15,Font=Enum.Font.GothamBold,
    TextColor3=ink,BackgroundColor3=ink,BorderSizePixel=0,AutoButtonColor=false,
    Size=UDim2.fromOffset(58,58),Active=true,Visible=false},29)
gradient(opener,rgb(155,118,255),rgb(77,50,176))
stroke(opener,lilac)
local launcherLabel=text(opener,"LauncherLabel",0,0,58,58,"Bhub",15,ink)
launcherLabel.TextXAlignment=Enum.TextXAlignment.Center
local drag,buttonX,buttonY=nil,14,84
local function dock(x,y)
    local size=gui.AbsoluteSize
    buttonX=math.clamp(x,6,math.max(6,size.X-64))
    buttonY=math.clamp(y,6,math.max(6,size.Y-64))
    opener.Position=UDim2.fromOffset(buttonX,buttonY)
end
local touch=Enum.UserInputType.Touch
local mouse=Enum.UserInputType.MouseButton1
opener.InputBegan:Connect(function(ev)
    if drag or not opener.Visible or not gui.Enabled then return end
    if ev.UserInputType~=touch and ev.UserInputType~=mouse then return end
    drag={source=ev,mouse=ev.UserInputType==mouse,x=ev.Position.X,y=ev.Position.Y,bx=buttonX,by=buttonY}
end)
local moved=inputService.InputChanged:Connect(function(ev)
    if not drag then return end
    if ev~=drag.source and not (drag.mouse and ev.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local dx,dy=ev.Position.X-drag.x,ev.Position.Y-drag.y
    if drag.dragged or dx*dx+dy*dy>=49 then
        drag.dragged=true
        dock(drag.bx+dx,drag.by+dy)
    end
end)
local ended=inputService.InputEnded:Connect(function(ev)
    if not drag or (ev~=drag.source and not (drag.mouse and ev.UserInputType==mouse)) then return end
    local dx,dy=ev.Position.X-drag.x,ev.Position.Y-drag.y
    local tap=not drag.dragged and dx*dx+dy*dy<49 and ev.UserInputState~=Enum.UserInputState.Cancel
    drag=nil
    if tap and gui.Enabled and opener.Visible then panel.Visible=true opener.Visible=false end
end)
local blurred=inputService.WindowFocusReleased:Connect(function() drag=nil end)
local logo=rect(panel,"Logo",14,12,36,36,ink,12)
gradient(logo,rgb(187,155,255),accent)
for i=0,2 do
    local line=rect(logo,"Bar",8+i*7,13-i*3,5,15+i*3,ink,3)
    line.Rotation=15
end
text(panel,"Brand",60,10,85,24,"Bhub",19)
text(panel,"Subtitle",61,32,94,14,"STUDIO   /   09",10,lilac)
local badge=text(panel,"FPS",0,0,72,34,"— FPS",13,mint)
badge.TextXAlignment=Enum.TextXAlignment.Center
local hide=btn(panel,"Hide",0,0,40,38,"−")
hide.TextSize=23
local graphics=btn(panel,"Graphics",0,0,96,38,"Giảm lag",slate)
local settings=btn(panel,"Settings",0,0,72,38,"Khác",slate)
-- Marketplace taxonomy and per-slot replacement rules.
local shop={group=1,buttons={},saved={},nextSave=0}
shop.groups={
    {"Tất cả"}, {"Bộ",nil,"BodyParts"},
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
    {"Cơ thể","Torso LeftArm RightArm LeftLeg RightLeg"}, {"Cả bộ",nil,"DynamicHeadAvatar"},
    {"Miễn phí"}, {"Mắt","EyeMakeup"}, {"Môi","LipMakeup"}, {"Tông da","FaceMakeup"}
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
    {"gói chuyển động",18,""},{"chuyển động",18,""},{"gói animation",18,""},{"animation",18,""},
    {"biểu cảm",19,""},{"điệu nhảy",19,"dance"},{"nhảy",19,"dance"},{"emote",19,""},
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
    if e.saved then return #e.items.." món" end
    if e.component then return "Trong gói" end
    if e.account then return "Avatar công khai" end
    if e.directOutfit then return "Bộ Roblox" end
    if e.price==nil then return "Chưa có giá" end
    return e.price==0 and "Miễn phí" or ("R$ "..tostring(e.price))
end
function shop.active(e,p)
    if not p then return false end
    if p.entry.id==e.id then return true end
    for _,item in ipairs(p.items) do if item.id==e.id then return true end end
    return false
end

local wardrobe=rect(panel,"SkinStudio",0,0,730,420)
local hero=rect(wardrobe,"Hero",14,60,200,306,ink,16)
gradient(hero,rgb(79,61,142),rgb(28,28,49))
local heroImg=pic(hero,"HeroArt",4,20,192,160)
shop.inspect=btn(hero,"Inspect3D",10,8,55,36,"3D",slate)
shop.splitButton=btn(hero,"SplitBundle",100,121,76,36,"Tách bộ",slate)
shop.splitButton.TextSize=12
shop.splitButton.Visible=false
shop.inspect.Visible=false
local favorite=btn(hero,"Favorite",152,9,39,36,"☆",slate)
favorite.TextSize=23
local title=text(hero,"Title",12,164,176,25,"",16)
local price=text(hero,"Cost",12,190,176,19,"",12,lilac)
local wearButton=btn(hero,"Wear",10,213,180,42,"Mặc ngay",accent)
local shuffle=btn(hero,"Shuffle",10,260,180,36,"Chọn giúp",slate)
local caption=text(hero,"Caption",12,10,125,18,"ĐANG CHỌN",11,lilac)
local right=rect(wardrobe,"Right",226,60,490,306)
local browse=btn(right,"Browse",0,0,100,38,"Catalog")
local server=btn(right,"Server",0,0,100,38,"Máy chủ")
local picks=btn(right,"Picks",0,0,100,38,"Tủ đồ")
local nav={browse,server,picks}
local underline=rect(right,"Underline",0,37,150,3,lilac,2)
local closet=rect(right,"Closet",0,46,490,262)
local input=ui("TextBox",closet,{Name="Keyword",Text="",PlaceholderText="Tên, ID, @user",
    Font=Enum.Font.Gotham,TextSize=14,TextColor3=ink,PlaceholderColor3=muted,
    BackgroundColor3=slate,ClearTextOnFocus=false,BorderSizePixel=0},11)
local search=btn(closet,"Search",0,0,60,36,"Tìm",tile)
local sortButton=btn(closet,"Sort",0,0,112,36,"Đề xuất  ▾",tile)
sortButton.TextSize=13
local filters={}
local sortLabels={"Đề xuất","Bán chạy","Mới","Giá thấp"}
local savedLabels={"Có sẵn","Đã lưu","Đã thử","Đang mặc"}
local shelves={}
for i,kind in ipairs(savedLabels) do
    shelves[i]=btn(closet,"Shelf"..i,0,0,100,35,kind,slate)
    shelves[i].TextSize=13
end
local strip=ui("ScrollingFrame",closet,{Name="Categories",BackgroundTransparency=1,BorderSizePixel=0,
    ScrollBarThickness=2,ScrollBarImageColor3=lilac,ScrollingDirection=Enum.ScrollingDirection.X,
    CanvasSize=UDim2.fromOffset(0,0),CanvasPosition=Vector2.new(0,0),Active=true,ClipsDescendants=true})
do
    local x=0
    for _,i in ipairs({1,2,18,19,3,4,8,20,21,32,5,6,7,9,10,11,12,13,14,15,16,17,
            22,23,24,25,26,27,28,29,30,31,33,34,35}) do
        local g=shop.groups[i]
        local width=math.max(52,math.min(126,25+(utf8.len(g[1]) or 6)*8))
        local b=btn(strip,"Category"..i,x,0,width,32,g[1],slate)
        b.TextSize=13
        shop.buttons[i]=b
        x=x+width+6
    end
    strip.CanvasSize=UDim2.fromOffset(x,0)
end
local grid=ui("ScrollingFrame",closet,{Name="Results",BorderSizePixel=0,BackgroundTransparency=1,
    ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=4,ScrollBarImageColor3=lilac,
    CanvasSize=UDim2.fromOffset(0,0),CanvasPosition=Vector2.new(0,0),Active=true,ClipsDescendants=true})
local more=btn(grid,"More",2,0,300,38,"Xem thêm",slate)
local empty=text(closet,"Empty",4,46,290,120,"",14,muted)
empty.TextWrapped=true
empty.TextXAlignment=Enum.TextXAlignment.Center
local cards={}
local columns,cardW,rowH,gridH=4,112,112,220
local draw
-- Reuse only the visible rows and one row of padding on either side.
for i=1,24 do
    local b=btn(grid,"Item"..i,0,0,112,104,"",ink)
    gradient(b,i%3==1 and rgb(62,54,99) or (i%3==2 and rgb(40,62,84) or rgb(68,48,76)),slate)
    local art=pic(b,"Preview",0,0,78,70)
    local label=text(b,"NameLabel",6,66,100,20,"",12)
    local cost=text(b,"Price",6,85,100,16,"",11,mint)
    local star=text(b,"Mark",7,3,20,20,"",15,lilac)
    local edge=stroke(b,lilac)
    b.Visible=false
    cards[i]={button=b,pic=art,title=label,cost=cost,star=star,edge=edge}
end
local menu=rect(closet,"Sorting",0,40,144,170,slate,12)
menu.Visible=false
menu.ZIndex=5
menu.Active=true
stroke(menu,rgb(75,72,104))
for i,label in ipairs(sortLabels) do
    local b=btn(menu,"Filter"..i,5,5+(i-1)*40,134,38,label,slate)
    b.ZIndex=6
    filters[i]=b
end
local extras=rect(panel,"Utilities",14,60,702,304,slate,16)
local back=btn(extras,"Back",12,12,115,38,"‹  Trang phục")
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
local hint=text(gfx,"Hint",0,160,396,54,"Chỉ giảm chi tiết môi trường. Avatar và phụ kiện được giữ nguyên.",13,muted)
hint.Font=Enum.Font.Gotham
hint.TextWrapped=true
local static=btn(sys,"Static",0,0,190,42,"Dáng tĩnh")
local photo=btn(sys,"Photo",0,0,200,42,"Ẩn menu để chụp ảnh",accent)
local timer=btn(sys,"Timer",0,0,190,42,"Ẩn trong 10s")
local log=text(sys,"Log",0,58,396,85,"",13,muted)
log.TextWrapped=true
log.TextYAlignment=Enum.TextYAlignment.Top
log.Font=Enum.Font.Gotham
local resetDock=btn(sys,"ResetDock",0,164,190,42,"Đặt lại nút")
local close=btn(sys,"Exit",0,164,190,42,"Đóng Bhub",rgb(66,37,52))
close.TextColor3=red
resetDock.Activated:Connect(function() dock(14,84) end)
local footer=rect(panel,"Footer",14,321,600,34)
local dot=rect(footer,"Dot",0,14,7,7,mint,4)
local message=text(footer,"Status",15,0,480,34,"",13,muted)
message.Font=Enum.Font.Gotham
message.TextWrapped=true
local saveSet=btn(footer,"SaveSet",0,0,84,36,"Lưu bộ",tile)
local undo=btn(footer,"Undo",0,0,89,36,"Về gốc")
local updateLine,layoutWidth,playerSearch=nil,490,false
local function fit()
    drag=nil
    dock(buttonX,buttonY)
    local size=gui.AbsoluteSize
    local tall=size.Y>size.X
    local w,h=tall and 370 or 730,tall and 646 or 454
    local rw=tall and 342 or 490
    panel.Size=UDim2.fromOffset(w,h)
    wardrobe.Size=panel.Size
    scale.Scale=math.min(1.25,math.max(.25,math.min((size.X-10)/w,(size.Y-10)/h)))
    place(hide,w-54,11,40,38)
    place(settings,w-130,11,68,38)
    place(graphics,w-232,11,94,38)
    place(badge,w-310,13,70,34)
    badge.Visible=not tall
    if tall then
        place(hero,14,60,342,154)
        place(heroImg,0,3,132,148)
        place(shop.inspect,5,112,47,36)
        place(shop.splitButton,55,112,74,36)
        place(favorite,294,8,39,36)
        place(caption,137,10,143,18)
        place(title,137,41,196,23)
        place(price,137,67,194,18)
        place(wearButton,136,100,100,42)
        place(shuffle,242,100,92,42)
    else
        place(hero,14,60,200,306)
        place(heroImg,4,18,192,152)
        place(shop.inspect,8,121,52,36)
        place(shop.splitButton,115,121,76,36)
        place(favorite,152,9,39,36)
        place(caption,12,10,130,18)
        place(title,12,165,176,23)
        place(price,12,188,176,18)
        place(wearButton,10,212,180,40)
        place(shuffle,10,258,180,38)
    end
    place(right,tall and 14 or 226,tall and 226 or 60,rw,306)
    layoutWidth=rw
    local cw=(rw-16)/3
    for i,b in ipairs(nav) do
        place(b,(i-1)*(cw+8),0,cw,36)
        b.BackgroundTransparency=1

    end
    for i,b in ipairs(shelves) do
        local sw=(rw-15)/4
        b.TextSize=tall and 12 or 13
        place(b,(i-1)*(sw+5),0,sw,36)
    end
    place(closet,0,46,rw,300)
    place(strip,0,42,rw,36)
    place(input,0,0,rw-(playerSearch and 62 or 180),36)
    place(search,rw-(playerSearch and 55 or 173),0,55,36)
    place(sortButton,rw-111,0,111,36)
    place(menu,rw-144,40,144,170)
    columns=tall and 3 or 4
    cardW=(rw-12-(columns-1)*8)/columns
    shop.gridHeight=tall and 278 or 252
    shop.width=rw
    gridH=shop.gridHeight-(strip.Visible and 38 or 0)
    place(grid,0,strip.Visible and 81 or 43,rw,gridH)
    place(empty,5,60,rw-10,140)
    for _,c in ipairs(cards) do
        place(c.pic,(cardW-76)/2,1,76,67)
        place(c.title,7,67,cardW-14,18)
        place(c.cost,7,85,cardW-14,16)
    end
    local ew=tall and 342 or 590
    place(extras,(w-ew)/2,(h-306)/2+4,ew,306)
    local content=ew-32
    local half=(content-8)/2
    place(sys,16,65,content,225)
    place(gfx,16,65,content,225)
    place(toggle,0,0,content,44)
    place(stats,0,52,content,20)
    place(profileLabel,0,85,content,18)
    for i,v in ipairs(options) do place(v.button,(i-1)*(content+8)/3,111,(content-16)/3,42) end
    place(hint,0,165,content,54)
    place(static,0,0,half,42)
    place(timer,half+8,0,half,42)
    place(photo,0,50,content,42)
    place(log,0,100,content,70)
    place(resetDock,0,180,half,42)
    place(close,half+8,180,half,42)
    place(footer,14,h-44,w-28,36)
    place(message,15,0,w-(saveSet.Visible and 230 or 140),36)
    place(saveSet,w-208,0,84,36)
    if shop.fitStudio then shop.fitStudio(w,h) end
    shop.panelWidth=w
    place(undo,w-117,0,89,36)
    if updateLine then updateLine() end
    if draw then draw() end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local closing,finished=false,false
local detail="Chỉ hiển thị trên máy bạn. Giá có sẵn là giá tham khảo. Không phát sinh giao dịch."
local function status(s,err)
    message.Text=s
    dot.BackgroundColor3=err and red or mint
    message.TextColor3=err and red or muted
end
local function issue(step,err)
    detail="["..step.."] "..tostring(err)
    log.Text=detail
    warn("Bhub "..detail)
    status(step.." · Xem lỗi ở Khác",true)
end
log.Text=detail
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
    if e.art then return e.art end
    if e.account then return "rbxthumb://type=Avatar&id="..e.account.."&w=150&h=150" end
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
draw=function()
    if drawing or not closet.Visible then return end
    drawing=true
    local rows=math.ceil(#visible/columns)
    local first=math.max(0,math.floor(scrollY()/rowH)-1)
    lastRow=first
    local pos=first*columns
    for i,c in ipairs(cards) do
        local idx=i+pos
        local e=visible[idx]
        c.button.Visible=e~=nil
        c.entry=e
        if e then
            place(c.button,2+((idx-1)%columns)*(cardW+8),2+math.floor((idx-1)/columns)*rowH,cardW,rowH-8)
            c.edge.Enabled=selected.id==e.id
            if c.id~=e.id then
                c.id=e.id
                c.pic.Image=thumbnail(e)
            end
            c.title.Text=e.title
            c.title.TextColor3=selected.id==e.id and lilac or ink
            c.cost.Text=shop.active(e,preview) and "Đang mặc" or shop.label(e)
            c.star.Text=pinned[e.id] and "★" or ""
        end
    end
    local load=canLoad() or (busy and tab=="catalog" and not shop.split)
    more.Visible=load and (#visible>0 or not busy) or false
    more.Text=busy and "Đang tải…" or (failed and "Thử lại" or "Xem thêm")
    place(more,2,rows==0 and 140 or rows*rowH+3,columns*(cardW+8)-8,38)
    grid.CanvasSize=UDim2.fromOffset(0,rows*rowH+(more.Visible and 48 or 0))
    empty.Visible=#visible==0
    drawing=false
end
local function refresh()
    shop.splitButton.Visible=tab=="catalog" and (shop.split~=nil or type(selected.id)=="number" or selected.bundleId~=nil)
    shop.splitButton.Text=shop.split and "Trở lại" or "Tách bộ"
    local noMatch=(tab=="server" or tab=="catalog") and #visible==0
    hero.Visible=not noMatch
    title.Text=selected.title
    local thumb=thumbnail(selected)
    if selected.assetId or selected.userId or selected.account or selected.directOutfit then thumb=thumb:gsub("&w=150&h=150","&w=420&h=420") end
    heroImg.Image=thumb
    price.Text=shop.label(selected)..(type(selected.id)=="number" and ("   /   #"..selected.id) or "")
    favorite.Text=pinned[selected.id] and "★" or "☆"
    favorite.TextColor3=pinned[selected.id] and mint or ink
    local on=shop.active(selected,preview)
    shop.inspect.Visible=preview~=nil and not loading
    saveSet.Visible=preview~=nil and not loading and wardrobe.Visible
    message.Size=UDim2.fromOffset(shop.panelWidth-(saveSet.Visible and 230 or 140),36)
    caption.Text=on and "ĐANG MẶC" or (selected.kind and shop.types[selected.kind][2] or (selected.userId and "NGƯỜI CHƠI" or "ĐANG CHỌN"))
    wearButton.Text=loading and "Đang tải…" or (on and "Tháo" or (selected.userId and "Sao chép" or (selected.kind=="EmoteAnimation" and "Phát thử" or "Mặc ngay")))
    wearButton.BackgroundColor3=loading and tile or (on and slate or accent)
    draw()
end
local function render(entries,reset)
    visible=entries
    if reset then grid.CanvasPosition=Vector2.new(0,0) end
    refresh()
end
local function selectEntry(e)
    if not e or closing then return end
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
    slot.button.Activated:Connect(function()
        if not pressed or pressed==slot.entry then selectEntry(slot.entry) end
        pressed=nil
    end)
end
shuffle.Activated:Connect(function()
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
    if p.notice then p.notice("Roblox chưa phát được động tác này.")
    else status("Chưa phát được "..key.." · Giữ dáng gốc",true) end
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
                    local ok,track=pcall(function()
                        if not p.actor:PlayEmoteAsync("BhubPreview") then return end
                        for _,tr in ipairs(p.animator:GetPlayingAnimationTracks()) do
                            local known=false
                            for _,existing in pairs(p.tracks) do if tr==existing then known=true break end end
                            if not known then return tr end
                        end
                    end)
                    if p.ended or seq~=p.sequence or p.errors[key] then
                        if ok then shop.stopTrack(track) end
                        return
                    end
                    if not ok or not track then shop.motionError(p,key) return end
                    p.tracks[key]=track
                    track.Looped=true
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

local function dispose(p)
    if not p then return end
    shop.endMotion(p)
    if p.binding then run:UnbindFromRenderStep(p.binding) end
    for _,c in ipairs(p.connections) do c:Disconnect() end
    for part,old in pairs(p.hidden) do
        pcall(function()
            if part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=old end
        end)
    end
    for _,v in ipairs(p.clothing or {}) do
        pcall(function()
            if v.obj.Parent==p.char and v.obj[v.key]==v.url then
                if v.created then v.obj:Destroy() else v.obj[v.key]=v.old end
            end
        end)
    end
    if p.base then p.base:Destroy() end
    if p.model then p.model:Destroy() end
    if p.layer then p.layer:Destroy() end
    if p.visuals then p.visuals:Destroy() end
end
local resumeLook
local function clearPreview()
    if shop.closeRoom then shop.closeRoom() end
    resumeLook=nil
    wearID=wearID+1
    loading=false
    dispose(preview)
    preview=nil
    if tab=="picks" and shelf==4 then shop.collection() else refresh() end
end
local function outfitFor(entry)
    if entry.outfit then return entry.outfit end
    local data=game:GetService("AssetService"):GetBundleDetailsAsync(entry.id)
    for _,item in ipairs(data.Items) do
        if (item.Type or item.type)=="UserOutfit" then return item.Id or item.id end
    end
    error("Bundle does not contain a wearable outfit")
end

-- A player entry uses a different key space from marketplace bundle IDs.
local function serverEntry(other)
    return {id="user:"..other.UserId,userId=other.UserId,title=other.DisplayName,username=other.Name}
end
local function getLook(entry)
    if entry.snapshot then return entry.snapshot:Clone() end
    if entry.account then return Players:GetHumanoidDescriptionFromUserIdAsync(entry.account) end
    if not entry.userId then
        local bundleOutfit=outfitFor(entry)
        return Players:GetHumanoidDescriptionFromOutfitIdAsync(bundleOutfit)
    end
    local other=Players:GetPlayerByUserId(entry.userId)
    assert(other and other~=player,"Người chơi đã rời máy chủ.")
    local character=other.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    assert(humanoid,"Nhân vật chưa tải xong. Hãy chọn lại sau khi hồi sinh.")
    local description=humanoid:GetAppliedDescription()
    assert(description,"Game không cung cấp ngoại hình hiện tại.")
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
local function buildLook(p,entry)
    local items={}
    if entry.saved then
        p.base=entry.base:Clone()
        p.original=entry.original
        p.source=entry.source
        items=table.clone(entry.items)
    elseif entry.kind then
        if preview then
            p.base=preview.base:Clone()
            p.original=preview.original
            p.source=preview.source
        else
            local hum=assert(p.char:FindFirstChildOfClass("Humanoid"),"Chờ nhân vật tải xong.")
            p.base=hum:GetAppliedDescription()
            p.original=true
        end
        local remove=false
        local slot=shop.types[entry.kind][1]
        for _,old in ipairs(preview and preview.items or {}) do
            if old.id==entry.id then remove=true
            elseif shop.types[old.kind][1]~=slot
                and not (slot=="shoes" and (old.kind=="LeftShoeAccessory" or old.kind=="RightShoeAccessory"))
                and not (old.kind=="Shoes" and (slot=="leftshoe" or slot=="rightshoe")) then
                items[#items+1]=old
            end
        end
        if not remove then items[#items+1]=entry end
        if remove and #items==0 and p.original then return nil end
        if remove then p.entry=items[#items] or p.source end
    else
        p.base=getLook(entry)
        p.source=entry
    end
    p.items=items
    p.native=p.original and #items>0
    p.rigid={}
    for _,v in ipairs(items) do
        local t=shop.types[v.kind]
        if t[4] and not t[5] and t[4]~="Eyebrow" and t[4]~="Eyelash" then
            p.rigid[t[4]]=true
        elseif not classic[v.kind] then
            p.native=false
        end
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
        local t=classic[e.kind]
        if not t then continue end
        local part=p.model:FindFirstChildOfClass(t[1])
        if not part or not part[t[2]] or part[t[2]]=="" then return false end
        p.templates[#p.templates+1]={class=t[1],key=t[2],url=part[t[2]]}
    end
    return true
end
-- A rigid cosmetic only needs one visual handle and two attachments. Keep
-- the original body, lighting, shadows and depth testing. No live welds.
function shop.rigidPlan(p)
    if not next(p.rigid) then return true end
    local list,found={},{}
    for _,accessory in ipairs(p.model:GetChildren()) do
        if not accessory:IsA("Accessory") then continue end
        local key=tostring(accessory.AccessoryType):match("([%w]+)$")
        if not p.rigid[key] then continue end
        if found[key] then return false end
        local handle=accessory:FindFirstChild("Handle")
        if not handle or not handle:IsA("BasePart") or handle:FindFirstChildOfClass("WrapLayer") then return false end
        local socket=handle:FindFirstChildOfClass("Attachment")
        if not socket then return false end
        local target
        for _,body in ipairs(p.char:GetChildren()) do
            if body:IsA("BasePart") then
                local obj=body:FindFirstChild(socket.Name)
                if obj and obj:IsA("Attachment") then target=obj break end
            end
        end
        if not target then return false end
        list[#list+1]={source=handle,target=target,inverse=socket.CFrame:Inverse()}
        found[key]=true
    end
    for key in pairs(p.rigid) do if not found[key] then return false end end
    p.handles=list
    return true
end
function shop.copyHandles(p)
    p.visuals=Instance.new("Folder")
    p.visuals.Name="BhubAccessories"
    for _,item in ipairs(p.handles) do
        local part=item.source:Clone()
        item.source=nil
        for _,v in ipairs(part:GetDescendants()) do
            if not (v:IsA("DataModelMesh") or v:IsA("Decal") or v:IsA("SurfaceAppearance")) then
                v:Destroy()
            end
        end
        part.Anchored=true
        part.CanCollide=false
        part.CanQuery=false
        part.CanTouch=false
        part.Massless=true
        part.CastShadow=true
        part.LocalTransparencyModifier=0
        part.Parent=p.visuals
        item.part=part
    end
end
function shop.bindRigid(p)
    local char=p.char
    local head=assert(char:FindFirstChild("Head"),"Nhân vật chưa có đầu.")
    local function mask(part)
        if not part:IsA("BasePart") or p.hidden[part]~=nil then return end
        local a=part:FindFirstAncestorOfClass("Accessory")
        if a and p.rigid[tostring(a.AccessoryType):match("([%w]+)$")] then
            p.hidden[part]=part.LocalTransparencyModifier
        end
    end
    for _,v in ipairs(char:GetDescendants()) do mask(v) end
    p.connections[#p.connections+1]=char.DescendantAdded:Connect(mask)
    local function frame()
        local camera=workspace.CurrentCamera
        local visible=camera and (head.Position-camera:GetRenderCFrame().Position).Magnitude>1
        for _,item in ipairs(p.handles) do
            if not item.target:IsDescendantOf(char) then error("Điểm gắn đã thay đổi.") end
            item.part.CFrame=item.target.WorldCFrame*item.inverse
        end
        local owner=visible and camera or nil
        if p.visuals.Parent~=owner then p.visuals.Parent=owner end
        for part,old in pairs(p.hidden) do
            if not part:IsDescendantOf(char) then
                if part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=old end
                p.hidden[part]=nil
            elseif visible then
                if part.LocalTransparencyModifier~=1 then part.LocalTransparencyModifier=1 end
            elseif part.LocalTransparencyModifier==1 then
                part.LocalTransparencyModifier=old
            end
        end
    end
    frame()
    p.binding="Bhub_Rigid_"..player.UserId.."_"..wearID
    run:BindToRenderStep(p.binding,Enum.RenderPriority.Last.Value-1,function()
        if preview~=p then return end
        local ok,err=pcall(frame)
        if not ok then clearPreview() issue("Gắn phụ kiện",err) end
    end)
end

local function dressClassic(p)
    p.clothing={}
    for _,v in ipairs(p.templates) do
        local obj=p.char:FindFirstChildOfClass(v.class)
        local created=not obj
        if not obj then obj=Instance.new(v.class) end
        p.clothing[#p.clothing+1]={obj=obj,key=v.key,old=obj[v.key],url=v.url,created=created}
        obj[v.key]=v.url
        if created then obj.Parent=p.char end
    end
    if p.handles then shop.bindRigid(p) end
    p.rig=p.handles and "3D" or "Classic"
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
    empty.Text=word=="" and "Chưa có người chơi khác trong máy chủ." or "Không tìm thấy người chơi."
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
local function rootOf(m)
    if not m then return nil end
    for _,key in ipairs({"HumanoidRootPart","LowerTorso","Torso","UpperTorso"}) do
        local part=m:FindFirstChild(key)
        if part and part:IsA("BasePart") then return part end
    end
    return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)
end
function shop.copySky(view)
    local sky=lighting:FindFirstChildOfClass("Sky")
    if sky then
        pcall(function()
            local copy=Instance.new("Sky")
            for _,face in ipairs({"Bk","Dn","Ft","Lf","Rt","Up"}) do
                copy["Skybox"..face]=sky["Skybox"..face]
            end
            copy.Parent=view
        end)
    end
end
-- Open a fitting room on demand. Only this temporary WorldModel is turned
-- by dragging. The scene camera, the player's rig and its tracks are read-only.
do
    local room=rect(panel,"Studio3D",0,0,730,454,bg,20)
    room.Active=true
    room.Visible=false
    room.ZIndex=10
    local heading=text(room,"StudioTitle",18,12,215,38,"Phòng thử 3D",18)
    local backToShop=btn(room,"StudioBack",0,0,92,38,"Quay lại",tile)
    local box=rect(room,"Backdrop",0,0,100,100,ink,16)
    gradient(box,rgb(55,50,82),rgb(26,30,48))
    local canvas=ui("ViewportFrame",box,{Name="StudioView",Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,BorderSizePixel=0,Active=true,Ambient=rgb(155,158,171),
        LightColor=rgb(255,245,234),LightDirection=Vector3.new(-.46,-.6,.8)})
    shop.copySky(canvas)
    local label=text(room,"StudioNote",15,0,240,28,"",13,lilac)
    label.TextXAlignment=Enum.TextXAlignment.Center
    local prev=btn(room,"PreviousPose",0,0,42,42,"‹")
    local pose=btn(room,"StudioPose",0,0,130,42,"Đứng",accent)
    local nextPose=btn(room,"NextPose",0,0,42,42,"›")
    local zoom=btn(room,"StudioZoom",0,0,90,42,"Cận mặt")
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
        place(heading,18,10,w-135,38)
        place(backToShop,w-108,10,92,38)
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
        pose.Text=choice[2]
        p.key=choice[1]
        p.displayed=nil
        if p.errors[p.key] then
            p.errors[p.key]=nil
            if p.tracks[p.key] then p.tracks[p.key]:Destroy() p.tracks[p.key]=nil end
            p.current=nil
        end
        label.Text=p.key=="Still" and "Kéo để xoay · Chạm tên dáng để đổi" or "Kéo để xoay · Đang tải chuyển động"
    end
    prev.Activated:Connect(function() cycle(-1) end)
    nextPose.Activated:Connect(function() cycle(1) end)
    pose.Activated:Connect(function() cycle(1) end)
    zoom.Activated:Connect(function()
        if not active then return end
        active.close=not active.close
        zoom.Text=active.close and "Toàn thân" or "Cận mặt"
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
        local model=Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15)
        if p~=active then model:Destroy() return end
        p.model=model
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
        p.world=ui("WorldModel",canvas,{Name="StudioWorld"})
        model.Parent=p.world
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
        if not next(p.fields) and not next(p.clips) then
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
        p.notice=function(msg) if p==active then label.Text=msg end end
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
            local playing=shop.playMotion(p,p.key~="Still" and p.key or nil,dt)
            if playing and p.displayed~=p.key then
                label.Text="Kéo để xoay · Chạm tên dáng để đổi"
            end
            p.displayed=playing and p.key or nil
        end)
    end
    shop.inspect.Activated:Connect(function()
        if not preview or loading or closing or active then return end
        local p={connections={},hidden={},items=table.clone(preview.items),angle=.16,tilt=.03}
        active=p
        menu.Visible=false
        room.Visible=true
        zoom.Text="Cận mặt"
        label.Text="Đang dựng mẫu 3D…"
        pose.Text="Đang tải"
        heading.Text="Phòng thử 3D"
        local desc=preview.base:Clone()
        local ok,err=pcall(function() build(p,assemble(desc,p.items)) end)
        desc:Destroy()
        if not ok and active==p then shop.closeRoom() issue("Phòng thử",err) end
    end)
    local size=gui.AbsoluteSize
    shop.fitStudio(size.Y>size.X and 370 or 730,size.Y>size.X and 646 or 454)
end

local function prepare(p)
    local model,char=p.model,p.char
    local root,anchor=rootOf(char),rootOf(model)
    assert(root,"Avatar chưa có phần thân")
    assert(anchor,"Bộ tải về chưa có phần thân")
    p.root=root
    local hum=char:FindFirstChildOfClass("Humanoid")
    local rig=model:FindFirstChildOfClass("Humanoid")
    local classic=(hum and hum.RigType==Enum.HumanoidRigType.R6) or char:FindFirstChild("Torso")~=nil
    local head=char:FindFirstChild("Head") or root
    local rise=0
    if rig and hum and root.Name=="HumanoidRootPart" then
        rise=rig.HipHeight+anchor.Size.Y/2-(classic and 2 or 0)-hum.HipHeight-root.Size.Y/2
    end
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
    p.stage="Đọc dáng"
    for _,j in ipairs(skeleton) do
        local target=model:FindFirstChild(j[1])
        local base=model:FindFirstChild(j[2])
        local key=j[3].."RigAttachment"
        local a=base and base:FindFirstChild(key)
        local b=target and target:FindFirstChild(key)
        if j[3]=="Root" and base and not a then a=base:FindFirstChild("RootAttachment") end
        local src=char:FindFirstChild(classic and j[4] or j[1])
        local joint=joints[target]
        if a and b and src and src:IsA("BasePart") and a:IsA("Attachment") and b:IsA("Attachment") then
            links[#links+1]={base,target,src,a.Position,b.Position}
        elseif joint and joint.Part0==base and src and src:IsA("BasePart") then
            links[#links+1]={base,target,src,joint.C0.Position,joint.C1.Position}
        end
    end
    -- The only moving objects we write to belong to a private, anchored preview.
    -- Cache neutral transforms before disabling its mechanical joints.
    local offsets,indices,followers,transforms={},{},{},{}
    for i,part in ipairs(p.parts) do
        indices[part]=i
        offsets[i]=anchor.CFrame:ToObjectSpace(part.CFrame)
    end
    local mechanics={}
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
                    followers[#followers+1]={indices[a],indices[b],rel}
                end
            end
            if joint.Enabled then mechanics[#mechanics+1]=joint end
            joint.Enabled=false
        elseif joint:IsA("Constraint") then
            if joint.Enabled then mechanics[#mechanics+1]=joint end
            joint.Enabled=false
        elseif joint:IsA("BodyMover") then
            joint:Destroy()
        end
    end
    for _,pair in ipairs(links) do
        pair[1],pair[2]=indices[pair[1]],indices[pair[2]]
    end
    p.dynamic=#links==#skeleton
    p.rig=classic and "R6" or (hum and "R15" or "Tùy biến")
    local rootIndex=indices[anchor]
    -- A WorldModel inside a passive ScreenGui has no physics connection to Workspace.
    -- Only the local display camera and the generated mesh parts are updated.
    p.layer=ui("ScreenGui",parent,{Name="BhubOutfit",ResetOnSpawn=false,DisplayOrder=-12,
        IgnoreGuiInset=true,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false})
    local view=ui("ViewportFrame",p.layer,{Name="OutfitView",Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,BorderSizePixel=0,Active=false,Interactable=false,Selectable=false,
        Visible=false,Ambient=rgb(182,182,196),LightColor=rgb(246,241,231),
        LightDirection=Vector3.new(-.5,-1,-.45)})
    -- Let the preview pick up the local sky and sun without changing game lighting.
    shop.copySky(view)
    local nextLight=0
    local function syncLight()
        local now=os.clock()
        if now<nextLight or not lighting.OutdoorAmbient then return end
        nextLight=now+.5
        local sun=lighting:GetSunDirection()
        local day=math.clamp(sun.Y*2.4,0,1)
        local ambient=lighting.Ambient:Lerp(lighting.OutdoorAmbient,.55)
        view.Ambient=ambient:Lerp(rgb(140,143,154),.42)
        view.LightDirection=day>0 and -sun or -lighting:GetMoonDirection()
        view.LightColor=rgb(133,153,197):Lerp(rgb(255,245,226),day)
    end

    local world=ui("WorldModel",view,{Name="DisplayWorld"})
    local mirror=ui("Camera",view,{Name="OutfitCamera"})
    view.CurrentCamera=mirror
    p.view=view
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances={char}
    ray.IgnoreWater=true
    -- Sample the camera after the default character and camera controllers.
    -- The preview and camera share the same local origin to avoid large world coordinates.
    local tooNear=false
    local accepted,elapsed,samples=nil,0,0
    local function obscured(origin,delta)
        local hit=workspace:Raycast(origin,delta,ray)
        if not hit then return false end
        local obj=hit.Instance
        return not obj or not obj:IsA("BasePart") or obj.Transparency<0.85
    end
    -- Keep vertical FOV and the optical center fixed. Render fewer transparent
    -- pixels in landscape without stretching the avatar. Widen immediately for
    -- large accessories, a side camera or zoom. Shrink only after a steady shot.
    local radius,ratio,steady=0,1,0
    for _,part in ipairs(p.parts) do
        local size=part.Size
        if size and size.Magnitude then
            radius=math.max(radius,(part.Position-anchor.Position).Magnitude+size.Magnitude*.5)
        end
    end
    radius=(radius+math.abs(rise))*1.35
    view.AnchorPoint=Vector2.new(.5,.5)
    view.Position=UDim2.fromScale(.5,.5)
    local function fitProjection(camera,point,dt)
        local size=camera.ViewportSize
        if not size or size.X<=0 or not point.X then return end
        local wanted=1
        if radius>0 and point.Z>radius and size.X>size.Y then
            local focal=.5*size.Y/math.tan(math.rad(camera.FieldOfView)*.5)
            local bounds=(math.abs(point.X-.5*size.X)*point.Z+radius*focal)/(point.Z-radius)
            wanted=math.clamp(math.ceil((bounds+24)*16/size.X)/8,.5,1)
        end
        if wanted>=ratio then steady=0 else steady=steady+(dt or 0) end
        if wanted>ratio or steady>.5 then
            steady=0
            ratio=wanted
            view.Size=UDim2.fromScale(ratio,1)
        end
    end

    local function inView(dt)
        syncLight()
        local camera=workspace.CurrentCamera
        if not camera then return false end
        if p.sceneCamera~=camera then
            p.sceneCamera=camera
            ray.FilterDescendantsInstances={char,camera}
        end
        local camCF=camera:GetRenderCFrame()
        local headDelta=head.Position-camCF.Position
        tooNear=headDelta.Magnitude<(tooNear and 1.42 or .86)
        local point=camera:WorldToViewportPoint(root.Position)
        if tooNear or point.Z<=0 then
            accepted,elapsed,samples=false,0,0
            return false
        end
        local torsoDelta=root.Position-camCF.Position
        local clear=not (obscured(camCF.Position,torsoDelta) and obscured(camCF.Position,headDelta))
        if accepted==nil or clear==accepted then
            accepted,elapsed,samples=clear,0,0
        else
            elapsed=elapsed+math.min(dt or 1/60,0.05)
            samples=samples+1
            if samples>=3 and elapsed>=(clear and .12 or .085) then
                accepted,elapsed,samples=clear,0,0
            end
        end
        if not accepted then return false end
        if mirror.FieldOfView~=camera.FieldOfView then mirror.FieldOfView=camera.FieldOfView end
        fitProjection(camera,point,dt)
        mirror.CFrame=camCF-root.CFrame.Position
        return true
    end
    local pelvis=char:FindFirstChild("LowerTorso")
    local lowerSocket=pelvis and pelvis:FindFirstChild("RootRigAttachment")
    local rootSocket=root:FindFirstChild("RootRigAttachment")
    local function align(dt)
        local cf=root.CFrame.Rotation+offset
        if p.animator and p.motion and model.Parent then
            local key=shop.movement(p)
            if key~="Emote" and not p.fields[key] then key=nil end
            local playing=shop.playMotion(p,key,dt)
            if p.playing~=playing then
                p.playing=playing
                for _,part in ipairs(p.parts) do part.Anchored=not playing or part==anchor end
                for _,joint in ipairs(mechanics) do joint.Enabled=playing end
            end
            if playing then
                anchor.CFrame=cf
                return
            end
        end
        -- Preserve authored hip translation (walk bob, emotes) as well as joint rotations.
        if p.dynamic and not forceStatic and pelvis and lowerSocket and rootSocket then
            local d=pelvis.CFrame:PointToWorldSpace(lowerSocket.Position)-root.CFrame:PointToWorldSpace(rootSocket.Position)
            if d.Magnitude<4 then cf=cf+d end
        end
        -- Compute the entire pose from one snapshot. Never integrate the previous
        -- frame or use a physical weld from the preview to the live character.
        for i,relative in ipairs(offsets) do transforms[i]=cf*relative end
        transforms[rootIndex]=cf
        if p.dynamic and not forceStatic then
            for _,pair in ipairs(links) do
                local rot=pair[3].CFrame.Rotation
                local pos=transforms[pair[1]]:PointToWorldSpace(pair[4])-rot:VectorToWorldSpace(pair[5])
                transforms[pair[2]]=CFrame.new(pos)*rot
            end
        end
        for _,pair in ipairs(followers) do
            transforms[pair[2]]=transforms[pair[1]]*pair[3]
        end
        for i,part in ipairs(p.parts) do part.CFrame=transforms[i] end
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
    model.Parent=world
    shop.playMood(p)
end
local function snapshot(p,id,name)
    local art=p.entry
    return {saved=true,id=id,title=name,art=art.art or thumbnail(art),base=p.base:Clone(),
        items=table.clone(p.items),source=p.source,original=p.original}
end
local function bind(p)
    local char=p.char
    local function mask(part)
        if p.hidden[part]~=nil or not part:IsA("BasePart") then return end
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
        local visibleNow=p.inView(dt)
        if visibleNow then
            p.align(dt)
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
        if p.shown~=visibleNow then
            p.shown=visibleNow
            p.view.Visible=visibleNow
        end
    end
    p.stage="Đồng bộ góc nhìn"
    frame()
    connect(char.DescendantAdded,function(part) if p.shown then mask(part) end end)
    connect(char.DescendantRemoving,unmask)
    p.stage="Đồng bộ"
    p.binding="Bhub_Outfit_"..tostring(player.UserId).."_"..tostring(wearID)
    run:BindToRenderStep(p.binding,Enum.RenderPriority.Last.Value-1,function(dt)
        if preview~=p then return end
        if player.Character~=char or not p.root.Parent or not p.model.Parent or not p.layer.Parent then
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
    if closing or loading or not entry then return end
    if preview and not entry.kind and preview.entry.id==entry.id then
        clearPreview()
        status("Đã về trang phục gốc.")
        return
    end
    local char=player.Character
    if not char then status("Chờ nhân vật xuất hiện.",true) return end
    resumeLook=nil
    wearID=wearID+1
    local token=wearID
    local function stale() return closing or token~=wearID or char~=player.Character end
    local p={entry=entry,char=char,stage="Phối đồ",hidden={},parts={},connections={}}
    loading=true
    refresh()
    status("Đang tải "..entry.title)
    local desc
    local ok,err=pcall(function()
        desc=buildLook(p,entry)
        if not desc or stale() then return end
        p.stage="Tạo trang phục"
        p.model=Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15)
        if stale() then return end
        p.stage="Hiển thị"
        local ready=false
        if p.native and collectClassic(p) then
            local success,valid=pcall(function()
                if not shop.rigidPlan(p) then return false end
                if p.handles then shop.copyHandles(p) end
                return true
            end)
            ready=success and valid
        end
        if ready then
            p.model:Destroy()
            p.model=nil
        else
            if p.visuals then p.visuals:Destroy() p.visuals=nil end
            p.handles=nil
            p.native=false
            prepare(p)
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
        refresh()
        issue(p.stage,err)
        return
    end
    if not desc then
        dispose(p)
        clearPreview()
        status("Đã tháo món cuối cùng.")
        return
    end
    -- Keep the current look intact while the new one loads.
    dispose(preview)
    preview=nil
    local applied,why=pcall(p.native and dressClassic or bind,p)
    if not applied then
        dispose(p)
        refresh()
        issue(p.stage,why)
        return
    end
    preview=p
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
        or (p.dynamic and "Đã đồng bộ dáng." or "Thiếu khớp chuẩn. Hiển thị dáng tĩnh."))
    log.Text=detail
    local action=entry.userId and "Đã sao chép" or (shop.active(entry,p) and "Đã mặc" or "Đã tháo")
    if p.current and p.errors[p.current] then status("Chưa phát được động tác · Giữ dáng gốc",true) return end
    if p.emote then action="Thử emote khi đứng yên" end
    status(action.." · "..entry.title..((not p.native and (forceStatic or not p.dynamic)) and " · Dáng tĩnh" or ""))
end
wearButton.Activated:Connect(function() wear(selected) end)
saveSet.Activated:Connect(function()
    if not preview or loading then return end
    shop.nextSave=shop.nextSave+1
    local name="Bộ "..shop.nextSave
    local look=snapshot(preview,"set:"..shop.nextSave,name)
    pinned[look.id]=look
    status(name.." đã lưu trong Tủ đồ › Đã lưu.")
    if tab=="picks" and shelf==2 then shop.collection() end
end)
static.Activated:Connect(function()
    forceStatic=not forceStatic
    highlight(static,forceStatic)
    static.Text=forceStatic and "Dáng tĩnh" or "Dáng tự động"
    status(forceStatic and "Giữ dáng đứng để chụp ảnh." or "Tự chọn dáng theo nhân vật.")
end)
static.Text="Dáng tự động"
function shop.collection()
    local list=featured
    empty.Text="Chưa có mẫu nào."
    if shelf==2 then
        list={}
        for _,e in pairs(pinned) do list[#list+1]=e end
        table.sort(list,function(a,b) return a.title<b.title end)
        empty.Text="Chạm ☆ trên ảnh lớn để lưu bộ bạn thích trong phiên này."
    elseif shelf==4 then
        list={}
        if preview then
            if preview.source then list[#list+1]=preview.source end
            for _,item in ipairs(preview.items) do list[#list+1]=item end
        end
        empty.Text="Chọn một món trong Catalog để bắt đầu phối đồ."
        if #list>0 then selected=list[#list] end
    elseif shelf==3 then
        list=history
        empty.Text="Những bộ đã mặc thử sẽ xuất hiện tại đây."
    end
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
    strip.Visible=tab=="catalog"
    gridH=shop.gridHeight-(strip.Visible and 38 or 0)
    place(grid,0,strip.Visible and 81 or 43,shop.width,gridH)
    for i,b in ipairs(shop.buttons) do highlight(b,shop.group==i) end
    sortButton.Text=sortLabels[category].."  ▾"
    for i,b in ipairs(filters) do highlight(b,i==category) end
    for i,b in ipairs(shelves) do
        b.Visible=tab=="picks"
        highlight(b,i==shelf)
    end
end
local function addRows(rows,direct)
    for _,item in ipairs(rows) do
        local id=tonumber(item.Id or item.id)
        local price=tonumber(item.Price or item.price or item.LowestPrice or item.lowestPrice)
        local priceStatus=item.PriceStatus or item.priceStatus
        if priceStatus=="Free" then price=0 end
        local product=tostring(item.ItemType or item.itemType or ""):match("([%w]+)$")
        local raw=item.BundleType or item.bundleType
        local body=shop.bundleTypes[tonumber(tostring(raw))] or tostring(raw):match("([%w]+)$")
        if body=="AvatarAnimations" then body="Animations" end
        local kind=shop.assetType(item.AssetType or item.AssetTypeId or item.assetType)
        local parts=item.BundledItems or item.bundledItems or item.Items
        local e
        local allowed=direct or (priceStatus~="Off Sale" and priceStatus~="OffSale"
            and (shop.group~=32 or price==0))
        if id and id>0 and allowed then
            if product=="Bundle" then
                if body=="BodyParts" or body=="DynamicHeadAvatar" then
                    e={id=id,bundled=parts}
                    for _,v in ipairs(parts or {}) do
                        if (v.Type or v.type)=="UserOutfit" then e.outfit=v.Id or v.id end
                    end
                elseif body=="Shoes" or body=="Animations" or body=="DynamicHead" then
                    e={id=body:lower()..":"..id,kind=body=="DynamicHead" and "HeadPack" or body,
                        bundleId=id,bundled=parts}
                end
            elseif product=="Asset" and kind and shop.types[kind] then
                e={id="asset:"..id,assetId=id,kind=kind}
            end
        end
        if e and not seen[e.id] then
            seen[e.id]=true
            e.title=item.Name or item.name or tostring(id)
            e.price=price
            results[#results+1]=e
        end
    end
end
function shop.direct(word)
    return word:match("^@[%w_]+$") or word:match("^%d+$") or word:match("^outfit:%d+$")
        or word:match("^bundle:%d+$") or word:match("^asset:%d+$")
        or word:match("roblox%.com/catalog/%d+") or word:match("roblox%.com/bundles/%d+")
        or word:match("roblox%.com/users/%d+") or word:match("roblox%.com/outfits/%d+")
end
function shop.lookup(word)
    if not shop.direct(word) then return nil end
    local user=word:match("^@([%w_]+)$")
    local account=tonumber(word:match("roblox%.com/users/(%d+)"))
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
-- Public catalog IDs for search outages. Prices and availability can change.
shop.samples={
    [18]={
        {Name="Elder Animation Package",Id=48,ItemType="Bundle",BundleType=2,BundledItems={{Id=892268340,AssetType=51},{Id=892267099,AssetType=55},{Id=892265784,AssetType=53},{Id=892267917,AssetType=52},{Id=892267521,AssetType=50},{Id=892269341,AssetType=48},{Id=892268710,AssetType=54}}},
        {Name="Pirate Animation Package",Id=55,ItemType="Bundle",BundleType=2,BundledItems={{Id=837024662,AssetType=51},{Id=837023892,AssetType=55},{Id=837023444,AssetType=53},{Id=837024350,AssetType=52},{Id=837024147,AssetType=50},{Id=837025325,AssetType=48},{Id=837025054,AssetType=54}}},
        {Name="Cartoony Animation Package",Id=56,ItemType="Bundle",BundleType=2,BundledItems={{Id=837011741,AssetType=51},{Id=837010234,AssetType=55},{Id=837009922,AssetType=53},{Id=837011171,AssetType=52},{Id=837010685,AssetType=50},{Id=837013990,AssetType=48},{Id=837012509,AssetType=54}}},
        {Name="Mage Animation Package",Id=63,ItemType="Bundle",BundleType=2,BundledItems={{Id=754637456,AssetType=51},{Id=754636298,AssetType=55},{Id=754635032,AssetType=53},{Id=754637084,AssetType=52},{Id=754636589,AssetType=50},{Id=754639239,AssetType=48},{Id=754638471,AssetType=54}}},
        {Name="Knight Animation Package",Id=68,ItemType="Bundle",BundleType=2,BundledItems={{Id=734327140,AssetType=51},{Id=734326330,AssetType=55},{Id=734325948,AssetType=53},{Id=734326930,AssetType=52},{Id=734326679,AssetType=50},{Id=734329002,AssetType=48},{Id=734327363,AssetType=54}}},
        {Name="Ninja Animation Package",Id=75,ItemType="Bundle",BundleType=2,BundledItems={{Id=658832408,AssetType=51},{Id=658831143,AssetType=55},{Id=658830056,AssetType=53},{Id=658832070,AssetType=52},{Id=658831500,AssetType=50},{Id=658833139,AssetType=48},{Id=658832807,AssetType=54}}},
        {Name="Levitation Animation Pack",Id=79,ItemType="Bundle",BundleType=2,BundledItems={{Id=619542203,AssetType=51},{Id=619544080,AssetType=55},{Id=619543231,AssetType=53},{Id=619542888,AssetType=52},{Id=619541867,AssetType=50},{Id=619541458,AssetType=48},{Id=619543721,AssetType=54}}},
        {Name="adidas Community Animation Pack",Id=2623795,Price=300,ItemType="Bundle",BundleType=2,BundledItems={{Id=126354114956642,AssetType=51},{Id=106810508343012,AssetType=55},{Id=124765145869332,AssetType=53},{Id=115715495289805,AssetType=52},{Id=93993406355955,AssetType=50},{Id=123695349157584,AssetType=48},{Id=106537993816942,AssetType=54}}},
        {Name="Cyberpsycho Glitch Pack",Id=222841386035460,Price=300,ItemType="Bundle",BundleType=2,BundledItems={{Id=119746358129482,AssetType=51},{Id=100111337369366,AssetType=55},{Id=80582666965985,AssetType=53},{Id=101553124918760,AssetType=52},{Id=100284631246078,AssetType=50},{Id=91302282894680,AssetType=48},{Id=73932254515337,AssetType=54}}},
        {Name="Rthro Animation Package",Id=356,Price=0,ItemType="Bundle",BundleType=2,BundledItems={{Id=2510235063,AssetType=51},{Id=2510242378,AssetType=55},{Id=2510238627,AssetType=53},{Id=2510236649,AssetType=52},{Id=2510233257,AssetType=50},{Id=2510230574,AssetType=48},{Id=2510240941,AssetType=54}}},
        {Name="Vibing Animation Pack",Id=118197814212593,Price=300,ItemType="Bundle",BundleType=2,BundledItems={{Id=83722924052224,AssetType=51},{Id=78358136553727,AssetType=55},{Id=89671418002934,AssetType=53},{Id=121746049115978,AssetType=52},{Id=95160187466407,AssetType=50},{Id=137813014236039,AssetType=48},{Id=133326424619130,AssetType=54}}},
        {Name="Cute Wave Animation Pack",Id=43226236383957,Price=300,ItemType="Bundle",BundleType=2,BundledItems={{Id=110604733161954,AssetType=51},{Id=105983703270796,AssetType=55},{Id=132565671235504,AssetType=53},{Id=75211096170063,AssetType=52},{Id=88582791671646,AssetType=50},{Id=134283157573581,AssetType=48},{Id=72620812593886,AssetType=54}}}
    },
    [19]={
        {Name="Salute",Id=3360689775,Price=0,ItemType="Asset",AssetType=61},
        {Name="Applaud",Id=5915779043,Price=0,ItemType="Asset",AssetType=61},
        {Name="Tilt",Id=3360692915,Price=0,ItemType="Asset",AssetType=61},
        {Name="Balenci - Shoot",Id=89598007624288,Price=55,ItemType="Asset",AssetType=61},
        {Name="Jamal Brazil Groove",Id=104131847054135,Price=55,ItemType="Asset",AssetType=61},
        {Name="Endless Aura Floating",Id=106708015414624,Price=55,ItemType="Asset",AssetType=61},
        {Name="headbop edit [OG]",Id=87668650071869,Price=55,ItemType="Asset",AssetType=61},
        {Name="Needy Roll Wave Dance",Id=88522952970107,Price=55,ItemType="Asset",AssetType=61},
        {Name="Wall Phase (GLITCH)",Id=79017619155911,Price=55,ItemType="Asset",AssetType=61},
        {Name="Godly Aura fly pose idle",Id=76361248833307,Price=55,ItemType="Asset",AssetType=61},
        {Name="Toc Toc Midas Dance",Id=78563142672686,Price=55,ItemType="Asset",AssetType=61},
        {Name="low cortisol pookie bear",Id=126680028271116,Price=55,ItemType="Asset",AssetType=61},
        {Name="Christmas Winter Ice Skating",Id=140700426367366,Price=55,ItemType="Asset",AssetType=61},
        {Name="🔥 I got that feeling 🔥",Id=96908245529644,Price=55,ItemType="Asset",AssetType=61},
        {Name="💀MM2 Fake Dead",Id=132384701706046,Price=55,ItemType="Asset",AssetType=61},
        {Name="Angry Bunny Stomp",Id=129137631307251,Price=55,ItemType="Asset",AssetType=61},
        {Name="Paris Bop",Id=80157425764591,Price=55,ItemType="Asset",AssetType=61},
        {Name="Needy V sit Split Drop",Id=125834937067780,Price=55,ItemType="Asset",AssetType=61},
        {Name="Psycho Teddy",Id=95325218641213,Price=55,ItemType="Asset",AssetType=61},
        {Name="ʚ ︵  adorable princess sitting pose",Id=75300958972158,Price=55,ItemType="Asset",AssetType=61},
        {Name="peaceful balance",Id=127949204568787,Price=55,ItemType="Asset",AssetType=61},
        {Name="Invisible",Id=110348711077449,Price=55,ItemType="Asset",AssetType=61},
        {Name="ReDreaming Angel - Angels of Delusion Dance ZZZ",Id=87891628617367,Price=55,ItemType="Asset",AssetType=61},
        {Name="Popular",Id=71302743123422,Price=55,ItemType="Asset",AssetType=61},
        {Name="You’re Under Arrest - ILLIT (Part 1 Chorus)",Id=96840108562842,Price=55,ItemType="Asset",AssetType=61}
    },
    [20]={
        {Name="Silly Fun",Id=299652,Price=0,ItemType="Bundle",BundleType=4,BundledItems={{Id=15938951781,AssetType=79},{Id=15938951885,AssetType=78}}},
        {Name="Man Face",Id=949,Price=0,ItemType="Bundle",BundleType=4,BundledItems={{Id=10725826963,AssetType=79},{Id=10725833199,AssetType=78}}},
        {Name="Check It",Id=968,Price=0,ItemType="Bundle",BundleType=4,BundledItems={{Id=11308945948,AssetType=79},{Id=11308935548,AssetType=78}}},
        {Name="Woman Face",Id=948,Price=0,ItemType="Bundle",BundleType=4,BundledItems={{Id=10725626210,AssetType=79},{Id=10725638029,AssetType=78}}}
    },
}
function shop.offline(group,word,filter)
    local shelf=shop.samples[group]
    if not shelf then return end
    local matches={}
    for _,v in ipairs(shelf) do
        if v.Name:lower():find(word:lower(),1,true) then matches[#matches+1]=v end
    end
    if filter==4 then table.sort(matches,function(a,b) return (a.Price or math.huge)<(b.Price or math.huge) end) end
    addRows(matches)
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
    params.IncludeOffSale=false
    params.SearchKeyword=word
    params.Limit=30
    params.SortType=({Enum.CatalogSortType.Relevance,Enum.CatalogSortType.Bestselling,
        Enum.CatalogSortType.RecentlyCreated,Enum.CatalogSortType.PriceLowToHigh})[filter]
    return params
end
local function beginFeed()
    shop.split=nil
    request=request+1
    busy,failed,pages=false,false,nil
    results,seen={},{}
    empty.Text="Đang tải avatar…"
    render(results,true)
end
fetch=function(advance)
    if closing or busy then return end
    if advance and (not pages or pages.IsFinished) then return end
    local token=request
    local filter,word,group=category,shop.keyword or query,shop.group
    local page=pages
    busy=true
    failed=false
    draw()
    if #results==0 then empty.Text="Đang tải avatar…" end
    local ok,err=pcall(function()
        if not advance then
            local direct=shop.lookup(word)
            if direct then
                if closing or token~=request then return end
                if direct.entry then results[1]=direct.entry else addRows({direct},true) end
                pages=nil
                return
            end
            local params=shop.params(filter,word,group)
            page=game:GetService("AvatarEditorService"):SearchCatalogAsync(params)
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
    if not advance and group<=2 and #results==0 and not shop.direct(word) and (not ok or not pages or pages.IsFinished) then
        local fallback={}
        for _,e in ipairs(featured) do
            if not seen[e.id] and string.find(string.lower(e.title),string.lower(word),1,true) then
                fallback[#fallback+1]=e
            end
        end
        if filter==4 then table.sort(fallback,function(a,b) return a.price<b.price end) end
        for _,e in ipairs(fallback) do
            results[#results+1]=e
            seen[e.id]=true
        end
    end
    local localResults=false
    if not advance and not shop.direct(word) and #results==0 and (not ok or not pages or pages.IsFinished) then
        shop.offline(group,word,filter)
        localResults=#results>0
    end
    if tab~="catalog" or shop.split then return end
    if #results>0 and ((not advance and scrollY()<5) or not hero.Visible) then selected=results[1] end
    empty.Text=ok and "Chưa thấy món phù hợp. Thử từ khóa khác hoặc đổi danh mục." or "Mạng chậm. Bấm Tìm để thử lại hoặc mở Tủ đồ."
    render(results,false)
    if failed then
        issue("Catalog",err)
        if #results>0 then status("Catalog chưa phản hồi. Đang hiện mẫu đã tải.") end
    else
        status(#results..(localResults and " mẫu dự phòng" or " kết quả")..(canLoad() and "  ·  Cuộn để xem thêm" or ""))
    end
end
local function reload(infer)
    if closing then return end
    query=input.Text:match("^%s*(.-)%s*$")
    local auto,term=shop.parse(query)
    if infer and auto then shop.group=auto end
    shop.keyword=term
    if infer and auto then
        local x=shop.buttons[auto].Position.X and shop.buttons[auto].Position.X.Offset or 0
        strip.CanvasPosition=Vector2.new(math.max(0,(x-30)*scale.Scale),0)
    end
    markFilters()
    beginFeed()
    fetch(false)
end
for i,button in ipairs(shop.buttons) do
    local n=i
    button.Activated:Connect(function()
        if tab~="catalog" then return end
        menu.Visible=false
        if n~=shop.group then input.Text="" end
        shop.group=n
        reload(false)
    end)
end
local catalogScroll=0
local previousTab="catalog"
local serverQuery=""
local function studioTab(key)
    return key=="catalog" or key=="server" or key=="picks"
end
updateLine=function()
    local index=tab=="server" and 2 or (tab=="picks" and 3 or 1)
    for i,b in ipairs(nav) do
        b.TextColor3=i==index and ink or muted
    end
    local rw=layoutWidth
    local w=(rw-16)/3
    place(underline,(index-1)*(w+8)+12,36,w-24,3)
end
show=function(nextTab)
    if tab=="catalog" then
        catalogScroll=shop.split and shop.split.scroll or grid.CanvasPosition.Y
        if shop.split then selected=shop.split.entry shop.split=nil end
        shop.catalogSelection=selected
    end
    if tab=="server" then serverQuery=input.Text end
    if studioTab(tab) then previousTab=tab end
    tab=nextTab
    menu.Visible=false
    wardrobe.Visible=studioTab(tab)
    closet.Visible=wardrobe.Visible
    extras.Visible=not wardrobe.Visible
    sys.Visible=tab=="system"
    gfx.Visible=tab=="graphics"
    section.Text=sys.Visible and "Chụp ảnh & cài đặt" or "Giảm lag"
    highlight(settings,sys.Visible)
    highlight(graphics,gfx.Visible)
    markFilters()
    updateLine()
    shop.inspect.Visible=preview~=nil and not loading
    saveSet.Visible=preview~=nil and not loading and wardrobe.Visible
    message.Size=UDim2.fromOffset(shop.panelWidth-(saveSet.Visible and 230 or 140),36)
    if not wardrobe.Visible then return end
    hero.Visible=true
    local isServer=tab=="server"
    playerSearch=isServer
    input.Visible=tab~="picks"
    search.Visible=input.Visible
    sortButton.Visible=tab=="catalog"
    input.Size=UDim2.fromOffset(layoutWidth-(isServer and 62 or 180),36)
    search.Position=UDim2.fromOffset(layoutWidth-(isServer and 55 or 173),0)
    input.PlaceholderText=isServer and "Tên hoặc @username" or "Tên, ID, @user"
    input.Text=isServer and serverQuery or query
    if tab=="catalog" then
        empty.Text=busy and "Đang tải…" or "Không có kết quả. Thử từ khóa khác."
        selected=shop.catalogSelection or results[1] or featured[1]
        render(results,false)
        grid.CanvasPosition=Vector2.new(0,catalogScroll)
        draw()
        status("Tìm tên, ID, @user hoặc outfit:ID")
    elseif tab=="picks" then
        shop.collection()
        status("Bộ đã lưu và đã mặc được giữ trong phiên này.")
    elseif isServer then
        roster(true)
    end
end
back.Activated:Connect(function() show(previousTab) end)
server.Activated:Connect(function() show("server") end)
local function doSearch()
    menu.Visible=false
    if tab=="server" then roster(true) return end
    if tab~="catalog" then return end
    category=1
    markFilters()
    reload(true)
end
sortButton.Activated:Connect(function() menu.Visible=not menu.Visible end)
for i,button in ipairs(filters) do
    local n=i
    button.Activated:Connect(function()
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
        shelf=n
        markFilters()
        shop.collection()
    end)
end
favorite.Activated:Connect(function()
    if pinned[selected.id] then
        pinned[selected.id]=nil
        status("Đã bỏ lưu "..selected.title)
    else
        pinned[selected.id]=(preview and preview.entry.id==selected.id) and preview.entry or selected
        status("Đã lưu vào Tủ đồ trong phiên này.")
    end
    if tab=="picks" and shelf==2 then shop.collection() else refresh() end
end)
local lastY=0
grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if drawing or closing or not closet.Visible then return end
    local y=scrollY()
    local down=y>lastY
    lastY=y
    if lastRow~=math.max(0,math.floor(y/rowH)-1) then draw() end
    if down and y>10 and tab=="catalog" and not busy and not failed and canLoad()
       and y+gridH>=math.ceil(#visible/columns)*rowH-70 then
        fetch(true)
    end
end)
local function fold()
    shop.closeRoom()
    menu.Visible=false
    panel.Visible=false
    opener.Visible=true
end
hide.Activated:Connect(fold)
picks.Activated:Connect(function() show("picks") end)
browse.Activated:Connect(function() show("catalog") end)
graphics.Activated:Connect(function() show(tab=="graphics" and previousTab or "graphics") end)
settings.Activated:Connect(function() show(tab=="system" and previousTab or "system") end)
search.Activated:Connect(doSearch)
more.Activated:Connect(function() if failed and not pages then reload() else fetch(true) end end)
input.FocusLost:Connect(function(enter) if enter then doSearch() end end)
undo.Activated:Connect(function() clearPreview() status("Đã về nhân vật gốc.") end)
local duration=10
timer.Activated:Connect(function()
    duration=duration==10 and 20 or (duration==20 and 5 or 10)
    timer.Text="Ẩn trong "..duration.."s"
    photo.Text="Ẩn menu để chụp ảnh"
end)
photo.Activated:Connect(function()
    if closing then return end
    fold()
    gui.Enabled=false
    task.delay(duration,function() if not closing then gui.Enabled=true end end)
end)
local respawn=player.CharacterRemoving:Connect(function()
    local old=resumeLook
    if preview then
        old=snapshot(preview,preview.entry.id,preview.entry.title)
        old.transient=true
    end
    clearPreview()
    resumeLook=old
    if old then status("Sẽ mặc lại khi hồi sinh.") end
end)
local returned=player.CharacterAdded:Connect(function(char)
    local old=resumeLook
    if not old or closing then return end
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
show("catalog")
beginFeed()
status("Chọn một bộ hoặc bấm Chọn giúp.")
task.defer(function() if not closing and not pages and not busy then fetch(false) end end)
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
            toggle.Text=scan and "Đang quét  ·  Chạm để tắt" or "Tắt giảm tải"
        elseif count>0 then
            toggle.Text=restart and "Đang áp dụng lựa chọn…" or "Đang khôi phục…"
        else
            toggle.Text="Bật giảm tải"
        end
        badge.Text=fps.." FPS"
        section.Text=gfx.Visible and ("Giảm lag · "..fps.." FPS") or "Chụp ảnh & cài đặt"
        stats.Text=count.." hiệu ứng và chi tiết đã giảm"
        badge.TextColor3=type(fps)=="number" and fps<30 and red or mint
        highlight(toggle,active)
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
        finished,closing=true,true
        worker:Disconnect()
        moved:Disconnect()
        ended:Disconnect()
        blurred:Disconnect()
        respawn:Disconnect()
        returned:Disconnect()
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
        frames,seconds=frames+1,seconds+dt
        if seconds>=1 then
            fps=math.floor(frames/seconds+0.5)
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
