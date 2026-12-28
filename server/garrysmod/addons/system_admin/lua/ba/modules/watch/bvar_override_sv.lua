


local PLAYER = FindMetaTable('Player')

-- function PLAYER:SetBVar(var, val)
--     -- local ba = sestlf._ba or {}
--     local ba = self._ba or {}
    
--     ba[var] = val

-- 	self._ba = ba

--     if var == 'adminmode' then
--         hook.Call('OnAdminModeStateChanged', nil, self, val)
--     end
-- end

function PLAYER:SetBVar(var, val)
	if (self._ba == nil) then
		self._ba = {}
	end
	self._ba[var] = val

    if var == 'adminmode' then
        hook.Call('OnAdminModeStateChanged', nil, self, val)
    end
end



