


local panel = FindMetaTable('Panel')

function panel:GetX() // if not exsist
    local x = self:GetPos()
    
    return x
end

function panel:GetY()
    local _, y = self:GetPos()

    return y
end

function panel:SetX(x)
    self:SetPos(x, self:GetY())
end

function panel:SetY(y)
    self:SetPos(self:GetX(), y)
end

function panel:Margin(x, y, x1, y1)
    self:DockMargin(x or 0, y or 0, x1 or 0, y1 or 0)
end



