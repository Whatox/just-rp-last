


ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Bag"
ENT.Category = "Uber Eats"
ENT.Author = "Venatuss"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Player")
end



