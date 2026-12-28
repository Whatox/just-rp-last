


sReward.RegisterReward("zpn_candy", function(ply, amount)
    if !zpn or !zpn.Candy or !zpn.Candy.AddPoints then return end
    
    zpn.Candy.AddPoints(ply, amount)
end, Material("sreward/money.png", "smooth"))



