


hook.Add("PlayerGiveSWEP", "DonateSWEP", function(ply, class, swep)
  if !IsValid(ply) then return false end

  local weapon = rp.cfg.RankWeapons[ply:GetUserGroup()]

  if ply:IsRoot() then return true end
  if !weapon then return end;
  for k, v in ipairs(weapon) do
    if v == class then
      return true
    end
  end

  return false
end)



