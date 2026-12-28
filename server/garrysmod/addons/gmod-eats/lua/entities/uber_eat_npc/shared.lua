


ENT.Type = "nextbot"
ENT.Base = "base_nextbot"
ENT.AutomaticFrameAdvance = true
ENT.Author = "Venatuss"
ENT.Spawnable = false
ENT.Category = "Uber Eats"
ENT.PrintName = "NPC"

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Client")
end



