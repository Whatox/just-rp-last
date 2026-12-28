


eui.JustBet = eui.JustBet or {}
eui.JustBet.cfg = eui.JustBet.cfg or {}
eui.JustBet.cfg.matches = {}

eui.JustBet.cfg.price = {
    min = 18500,
    max = 10000000
}

local cfg = eui.JustBet.cfg

function cfg:AddMatch(gameIcon, team1, color1, team2, color2, start)
    self.matches[#self.matches + 1] = {
        gameIcon = gameIcon,
        team1 = team1,
        color1 = color1,
        team2 = team2,
        color2 = color2, 
        start = start,
    }
end

function eui.JustBet.GetItemByName(name)
    local tbl = {}
    
    for k, v in next, eui.JustBet.cfg.matches do
        if v.team1 == name then
            tbl = v      

            break
        end
    end

    return tbl
end

local function generateColor()
    local colors = {
        {255, math.random(0, 255), math.random(0, 128)},
        {math.random(0, 255), 255, math.random(0, 128)},
        {math.random(0, 128), math.random(0, 255), 255},
    }

    local chosenColor = colors[math.random(1, #colors)]
    return {r = chosenColor[1], g = chosenColor[2], b = chosenColor[3], a = 255}
end

local path = 'materials/eui/just_bet/'
local path2 = 'materials/eui/default/'

eui.AddMaterial(path, 'csgo')
eui.AddMaterial(path, 'valorant')
eui.AddMaterial(path, 'dota')
eui.AddMaterial(path, 'arrow')
eui.AddMaterial(path, 'clock')
eui.AddMaterial(path, 'frame')
eui.AddMaterial(path, 'image')
eui.AddMaterial(path, 'time_left')
eui.AddMaterial(path2, 'logo')
eui.AddMaterial(path2, 'logo1')

cfg:AddMatch(eui.Material('just_bet', 'csgo'), 
    'Team Apex', generateColor(), 
    'Shadow Warriors', generateColor(), 
    '08:30'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'), 
    'team1', generateColor(), 
    'team2', generateColor(), 
    '09:00'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Legion of Gamers', generateColor(), 
    'Cyber Knights', generateColor(), 
    '09:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Digital Demons', generateColor(), 
    'Iron Falcons', generateColor(), 
    '10:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Elite Squad', generateColor(), 
    'Phantom Hawks', generateColor(), 
    '10:30'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Vortex Vipers', generateColor(), 
    'Quantum Strike', generateColor(), 
    '11:00'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Infinity Esports', generateColor(), 
    'Nexus Titans', generateColor(), 
    '11:30'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Mystic Mavericks', generateColor(), 
    'Thunderclap Squad', generateColor(), 
    '12:00'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Rogue Ninjas', generateColor(), 
    'Blaze Brigade', generateColor(), 
    '12:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Crimson Wolves', generateColor(), 
    'Silent Assassins', generateColor(), 
    '13:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Storm Chasers', generateColor(), 
    'Arcane Guardians', generateColor(), 
    '13:30'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Tempest Tornadoes', generateColor(), 
    'Valor Vanguards', generateColor(), 
    '14:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Atomic Bombers', generateColor(), 
    'Celestial Storm', generateColor(), 
    '15:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Radiant Raptors', generateColor(), 
    'Turbo Turtles', generateColor(), 
    '16:00'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Blitz Brigade', generateColor(), 
    'Fabled Fighters', generateColor(), 
    '16:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Horizon Hunters', generateColor(), 
    'Phoenix Reborn', generateColor(), 
    '17:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Torque Titans', generateColor(), 
    'Delta Force', generateColor(), 
    '18:00'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Empyrean Eagles', generateColor(), 
    'Zombie Squad', generateColor(), 
    '19:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Night Fury', generateColor(), 
    'Alpha Centauri', generateColor(), 
    '20:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Enigma Squad', generateColor(), 
    'Silver Wolves', generateColor(), 
    '20:30'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Bulletproof Bandits', generateColor(), 
    'Cyber Panthers', generateColor(), 
    '21:30'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Sable Serpents', generateColor(), 
    'Vendetta Vortex', generateColor(), 
    '22:00'
)

cfg:AddMatch(eui.Material('just_bet', 'valorant'),
    'Wraith Warriors', generateColor(), 
    'Omega Force', generateColor(), 
    '22:30'
)

cfg:AddMatch(eui.Material('just_bet', 'dota'),
    'Savage Predators', generateColor(), 
    'Stormbringers', generateColor(), 
    '23:00'
)

cfg:AddMatch(eui.Material('just_bet', 'csgo'),
    'Binary Bandits', generateColor(), 
    'Radiant Kings', generateColor(), 
    '23:30'
)



