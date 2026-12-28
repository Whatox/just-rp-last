enc = enc or {}
enc.clrs = enc.clrs or {}
enc.clrs.inbg1 = enc.clrs.inbg1 or Color(22, 22, 22, 220)
enc.clrs.inbg2 = enc.clrs.inbg2 or Color(32, 32, 32, 220)
enc.clrs.rose = enc.clrs.rose or Color(180, 53, 52)
-- "addons\\ui_cmenu\\lua\\autorun\\client\\cl_cmenu.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local box = draw.RoundedBox
local boxex = draw.RoundedBoxEx
local text = draw.SimpleText
local setfont = surface.SetFont
local getsize = surface.GetTextSize
local RNDX = include("autorun/client/rndx.lua")
local mat1 = Material("cmenu/right.png", "smooth mips")

local leftpanel, chk
local selected 

hook.Add("OnContextMenuOpen", "new.enccmenu.open", function()
    if IsValid(enccmenumfr) then return end
    selected = nil
    enccmenumfr = vgui.Create('EditablePanel')
    enccmenumfr:SetSize(enc.w(300),enc.h(595)+enc.h(66))
    enccmenumfr:SetX(enc.w(27))
    enccmenumfr:MakePopup()

    do
        chk = vgui.Create('Panel', enccmenumfr)
        chk:Dock(TOP)
        chk:SetTall(enc.h(59))
        function chk:Paint(w,h)
            RNDX.Draw(6, 0, 0, w, h,  nil, RNDX.BLUR)
            RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
        end

        local chkb = ui.Create('ui_checkbox', chk)
        chkb:SetPos(enc.w(16),enc.h(18))
        chkb:SetText('Вид от третьего лица')
        chkb:SetFont('MKfont.17')
        chkb:SizeToContents()
        chkb:SetConVar('enable_thirdperson')
        chkb:SetMouseInputEnabled(true)
    end

    local fr = vgui.Create('Panel', enccmenumfr)
    fr:Dock(FILL)
    fr:DockMargin(0,enc.h(7),0,0)
    function fr:Paint(w,h)
        RNDX.Draw(6, 0, 0, w, h,  nil, RNDX.BLUR)
        RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
    end

    local categories = {}
    do
        for i, data in ipairs(enccmenu) do
            local tc = data.cat or "Другое"
            categories[tc] = categories[tc] or {}
            categories[tc][i] = data
        end
    end

    -- список действий в прокрутке, чтобы нижние пункты не уходили за экран
    local scroll = vgui.Create('DScrollPanel', fr)
    scroll:Dock(FILL)
    scroll:DockMargin(0, enc.h(17), 0, enc.h(8))
    local sbar = scroll:GetVBar()
    sbar:SetWide(enc.w(4))
    sbar:SetHideButtons(true)
    sbar.Paint = function(s, w, h) RNDX.Draw(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
    sbar.btnGrip.Paint = function(s, w, h) RNDX.Draw(2, 0, 0, w, h, s.Hovered and enc.clrs.rose or Color(255, 255, 255, 60)) end

    local bpanel = vgui.Create('Panel', scroll)
    bpanel:Dock(TOP)
    bpanel:SetTall(enc.h(595))

    local y = 0
    do
        for catKey, catName in ipairs(enccmenu.sorted) do
            if catName.checkcat and not catName.checkcat(LocalPlayer()) then continue end

            local keys = table.Count(categories[catName.name])
            for k, v in pairs(categories[catName.name]) do
                if v.check and not v.check(LocalPlayer()) then keys = keys - 1 end
            end
            
            local yy = (enc.h(40)*keys)

            local category = vgui.Create('Panel', bpanel)
            category:Dock(TOP)
            category:DockMargin(enc.w(19),0,enc.w(19),enc.h(7))
            category:SetSize(bpanel:GetWide(), enc.h(15) + (yy))

            setfont('MKfont.18')
            local fixes = vgui.Create('Panel', category)
            fixes:Dock(TOP)
            fixes:SetTall(enc.h(15))
            fixes:SetText('')
            fixes.Paint = function(s,w,h)
                text(catName.name,'MKfont.18',enc.w(5),h/2,enc.clrs.whiteaa,0,1)
                local x = getsize(catName.name)
                draw.RoundedBox(0,x+enc.w(10),h/2+1,w,1,enc.clrs.whiteaa)
            end

            for k, v in pairs(categories[catName.name]) do
                if v.check and not v.check(LocalPlayer()) then continue end

                local doxya = v.buts and v.buts or false -- нейминг имба

                local item = vgui.Create('DButton', category)
                item:Dock(TOP)
                item:DockMargin(0,enc.h(8),0,0)
                item:SetTall(enc.h(32))
                item:SetText('')
                function item:Paint(w,h)
                    local isHovered = self:IsHovered()
                    local isSelected = (selected == self) 
                    
                    self.hoverLerp = self.hoverLerp or 0
                    self.hoverLerp = Lerp(FrameTime() * 12, self.hoverLerp, isHovered and 1 or 0)
                    
                    local fourthColor = Color(
                        Lerp(self.hoverLerp, enc.clrs.inbg2.r, enc.clrs.rose.r),
                        Lerp(self.hoverLerp, enc.clrs.inbg2.g, enc.clrs.rose.g),
                        Lerp(self.hoverLerp, enc.clrs.inbg2.b, enc.clrs.rose.b),
                        Lerp(self.hoverLerp, enc.clrs.inbg2.a, 255)
                    )
                    
                    RNDX.Draw(8,0,0,w,h, fourthColor)
                    text(v.name,'MKfont.15',enc.w(32),h/2,enc.clrs.white,0,1)

                    if isSelected then
                        surface.SetMaterial(Material("cloud/cmenu/arrow.png", "mips smooth"))
                        surface.SetDrawColor(enc.clrs.white)
                        surface.DrawTexturedRect(w - enc.w(20), h/2 - enc.h(5), enc.w(5), enc.h(10))
                    end

                    surface.SetMaterial(v.mat)
                    surface.SetDrawColor(255,255,255)
                    surface.DrawTexturedRect(enc.w(8),enc.h(9),enc.w(16),enc.h(16))
                end
                function item:DoClick()
                    if IsValid(leftpanel) then 
                        leftpanel:Remove() 
                        if selected == self then
                            selected = nil
                            return
                        end
                    end
                    selected = self

                    if doxya then
                        leftpanel = vgui.Create('Panel')
                        leftpanel:SetPos(enccmenumfr:GetWide()+enccmenumfr:GetX()+enc.w(7),enccmenumfr:GetY() + enc.h(66))
                        leftpanel:SetSize(enc.w(291),100)
                        leftpanel:MakePopup()
                        function leftpanel:Paint(w,h)
                            RNDX.Draw(6, 0, 0, w, h,  nil, RNDX.BLUR)
                            RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
                        end

                        local y = enc.h(15)
                        for k, v in ipairs(doxya) do
                            local litem = vgui.Create('DButton', leftpanel)
                            litem:SetPos(enc.w(14),y)
                            litem:SetSize(enc.w(262),enc.h(32))
                            litem:SetText('')
                            function litem:Paint(w,h)
                                local isHovered = self:IsHovered()
                                
                                self.hoverLerp = self.hoverLerp or 0
                                self.hoverLerp = Lerp(FrameTime() * 12, self.hoverLerp, isHovered and 1 or 0)
                                
                                local fourthColor = Color(
                                    Lerp(self.hoverLerp, enc.clrs.inbg2.r, enc.clrs.rose.r),
                                    Lerp(self.hoverLerp, enc.clrs.inbg2.g, enc.clrs.rose.g),
                                    Lerp(self.hoverLerp, enc.clrs.inbg2.b, enc.clrs.rose.b),
                                    Lerp(self.hoverLerp, enc.clrs.inbg2.a, 255)
                                )
                                
                                RNDX.Draw(8,0,0,w,h, fourthColor)
                                text(v.name,'MKfont.15',enc.w(32),h/2,enc.clrs.white,0,1)

                                surface.SetMaterial(v.mat)
                                surface.SetDrawColor(255,255,255)
                                surface.DrawTexturedRect(enc.w(8),enc.h(9),enc.w(16),enc.h(16))
                            end
                            litem.DoClick = v.func
                            y = y + enc.h(39)
                        end
                        leftpanel:SetTall(y + enc.h(6))
                    else
                        selected = nil
                        v.func()
                    end
                end
            end
            y = y + yy + enc.h(25)
        end
    end
    bpanel:SetTall(y)
    -- не заходим на карточку игрока внизу слева: максимум до неё, остальное — прокруткой
    local maxH = ScrH() - enc.h(140) - 260
    enccmenumfr:SetTall(math.min(y + enc.h(66) + enc.h(25), maxH))
    enccmenumfr:SetY(enc.h(140))
end)

do
    hook.Add("OnContextMenuClose", "new.enccmenu.close", function()
        if IsValid(enccmenumfr) then enccmenumfr:Remove() end
        if IsValid(chk) then chk:Remove() end
        if IsValid(leftpanel) then leftpanel:Remove() end
        selected = nil
    end)
end
