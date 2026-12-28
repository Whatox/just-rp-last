


local meta = FindMetaTable('Player')

function meta:GetPingColor()
    c = self:Ping()
    local clr
    if c < 120 then
        clr = Color(125,217,33)
    elseif c < 200 then
        clr = Color(217,132,33)
    else
        clr = Color(217,33,33)       
    end
    return clr
end

enc.icons = {
    ['root'] = Material('icon16/application_xp_terminal.png'),
    ['curator'] = Material('icon16/tux.png'),
    ['manager'] = Material('icon16/world.png'),
    ['dep-manager'] = Material('icon16/award_star_add.png'),
    ['vs-sostav'] = Material('icon16/award_star_gold_3.png'),
    ['ls-sostav'] = Material('icon16/award_star_silver_2.png'),
    ['administrator'] = Material('icon16/award_star_bronze_1.png'),
    ['moderator'] = Material('icon16/brick_add.png'),
    ['helper'] = Material('icon16/book.png'),

    ['d-sponsor'] = Material('icon16/money_dollar.png'),
    ['d-owner'] = Material('icon16/ruby.png'),
    ['d-hadmin'] = Material('icon16/bell.png'),
    ['d-sadmin'] = Material('icon16/lightning.png'),
    ['d-padmin'] = Material('icon16/star.png'),
    ['d-admin'] = Material('icon16/flag_blue.png'),
    ['d-moderator'] = Material('icon16/shield.png'),
    ['vip'] = Material('icon16/heart.png'),
    ['user'] = Material('icon16/user.png'),
}




