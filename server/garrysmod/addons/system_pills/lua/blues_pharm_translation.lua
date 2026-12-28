--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/blues_pharm_translation.lua <
    > Callstack: addons/system_pills/lua/autorun/sh_blues_pharmaceuticals.lua:5 <
]]

BLUES_PHARMA = BLUES_PHARMA or {}
BLUES_PHARMA.TRANS = {}
 
--Generate translations
BLUES_PHARMA.TRANS.MoneySign = "$"
BLUES_PHARMA.TRANS.Selected = "выбранный"
BLUES_PHARMA.TRANS.Pour = "Нажмите «E» на стакан, чтобы налить"
BLUES_PHARMA.TRANS.Cancel = "Нажмите «X» для отмены"
BLUES_PHARMA.TRANS.FeelingBetter = "Вы начинаете чувствовать себя лучше."
BLUES_PHARMA.TRANS.Overdosed = "Вы передозировали!"
BLUES_PHARMA.TRANS.OverdoseWarning = "Ты не чувствуешь себя слишком хорошо. Вы боитесь, что если вы примете больше лекарств, вы можете передозировать."
BLUES_PHARMA.TRANS.NotEnoughtLiquid = "Для этого не хватает жидкости!"
BLUES_PHARMA.TRANS.BeakerIsFull = "В стакане недостаточно места для этого!"
BLUES_PHARMA.TRANS.RequiresCooking = "Требуется готовить!"
BLUES_PHARMA.TRANS.RequiresFreezing = "Требуется заморозка!"
BLUES_PHARMA.TRANS.ReadyForPressing = "Готов к прессу!"
BLUES_PHARMA.TRANS.Beaker = "Мензурка"
BLUES_PHARMA.TRANS.Contents = "Содержание"
BLUES_PHARMA.TRANS.BurnedChemicals = "Сгоревшие химикаты"
BLUES_PHARMA.TRANS.NPCBringPills = "Приходи когда будут таблетки!"
BLUES_PHARMA.TRANS.NPCSellPills = "Вы продали таблетки за %s!" 

BLUES_PHARMA.TRANS.DamageBuffStart = "[Эффект] Ваш буст урона начался."
BLUES_PHARMA.TRANS.DamageResistanceStart  = "[Эффект] Ваше сопротивление урону началось."
BLUES_PHARMA.TRANS.PassiveStart  = "[Эффект] Ваше пассивное исцеление началось."
BLUES_PHARMA.TRANS.SpeedJumpStart  = "[Эффект] Ваша скорость и ускорение прыжка начались." 

BLUES_PHARMA.TRANS.DamageBuffExpire = "[Эффект] Срок действия вашего урона истек."
BLUES_PHARMA.TRANS.DamageResistanceExpire = "[Эффект] Ваше сопротивление урону истекло."
BLUES_PHARMA.TRANS.PassiveHealing = "[Эффект] Ваше пассивное исцеление истекло."
BLUES_PHARMA.TRANS.SpeedJumpExpired = "[Эффект] Ваша скорость и ускорение прыжка истекли." 

BLUES_PHARMA.TRANS.DoubleTime = "[Эффект] Удвойте оставшееся время медицинских бустов, если они еще не были улучшены."

BLUES_PHARMA.TRANS.PillMarket = "Рынок таблеток"
BLUES_PHARMA.TRANS.SellPillHere = "Продайте таблетки здесь"

--Book related translations
BLUES_PHARMA.TRANS.BOOK = {}
BLUES_PHARMA.TRANS.BOOK.Pour = "Налейте следующие химикаты в стакан."
BLUES_PHARMA.TRANS.BOOK.PourComplete = "После завершения заливки поместите стакан на бунзеновскую горелку примерно на %s минут. Обязательно регулярно перемешивайте, чтобы предотвратить горение."
BLUES_PHARMA.TRANS.BOOK.CookComplete = "После завершения нагрева поместите стакан в морозильную камеру на %s минут, чтобы заморозить вещество."
BLUES_PHARMA.TRANS.BOOK.FreezeComplete = "После завершения замораживания вылейте содержимое в пресс для таблеток, чтобы напудрить порошкообразную жидкость в таблетку и разлить в бутылки."
BLUES_PHARMA.TRANS.BOOK.MiniTutorial1 = [[Добро пожаловать в это руководство для медиков. В этой книге вы найдете множество различных рецептов, которые помогут вам создать целый ряд фармацевтических препаратов, таких как: аспирин, стероиды и витамины. Нажмите стрелки внизу страницы, чтобы просмотреть содержимое книг. Вы также можете нажать: ESC, X или щелкнуть книгу, чтобы закрыть ее. Повеселись!]]
BLUES_PHARMA.TRANS.BOOK.MiniTutorial2 = [[Вы можете сделать любую сущность в вертикальном положении, используя SHIFT + E. Если вам нужно опорожнить стакан, вы можете сделать это, используя ALT + E. Нажмите E на химическом веществе, чтобы выбрать его, затем нажмите E на химическом стакане, чтобы вылить это химическое вещество в него.]]
BLUES_PHARMA = BLUES_PHARMA or {}
BLUES_PHARMA.TRANS = {}
 
--Generate translations
BLUES_PHARMA.TRANS.MoneySign = "$"
BLUES_PHARMA.TRANS.Selected = "выбранный"
BLUES_PHARMA.TRANS.Pour = "Нажмите «E» на стакан, чтобы налить"
BLUES_PHARMA.TRANS.Cancel = "Нажмите «X» для отмены"
BLUES_PHARMA.TRANS.FeelingBetter = "Вы начинаете чувствовать себя лучше."
BLUES_PHARMA.TRANS.Overdosed = "Вы передозировали!"
BLUES_PHARMA.TRANS.OverdoseWarning = "Ты не чувствуешь себя слишком хорошо. Вы боитесь, что если вы примете больше лекарств, вы можете передозировать."
BLUES_PHARMA.TRANS.NotEnoughtLiquid = "Для этого не хватает жидкости!"
BLUES_PHARMA.TRANS.BeakerIsFull = "В стакане недостаточно места для этого!"
BLUES_PHARMA.TRANS.RequiresCooking = "Требуется готовить!"
BLUES_PHARMA.TRANS.RequiresFreezing = "Требуется заморозка!"
BLUES_PHARMA.TRANS.ReadyForPressing = "Готов к нажатию!"
BLUES_PHARMA.TRANS.Beaker = "Мензурка"
BLUES_PHARMA.TRANS.Contents = "Содержание"
BLUES_PHARMA.TRANS.BurnedChemicals = "Сгоревшие химикаты"
BLUES_PHARMA.TRANS.NPCBringPills = "Приходи когда будут таблетки!"
BLUES_PHARMA.TRANS.NPCSellPills = "Вы продали таблетки за %s!" 

BLUES_PHARMA.TRANS.DamageBuffStart = "[Эффект] Ваш буст урона начался."
BLUES_PHARMA.TRANS.DamageResistanceStart  = "[Эффект] Ваше сопротивление урону началось."
BLUES_PHARMA.TRANS.PassiveStart  = "[Эффект] Ваше пассивное исцеление началось."
BLUES_PHARMA.TRANS.SpeedJumpStart  = "[Эффект] Ваша скорость и ускорение прыжка начались." 

BLUES_PHARMA.TRANS.DamageBuffExpire = "[Эффект] Срок действия вашего урона истек."
BLUES_PHARMA.TRANS.DamageResistanceExpire = "[Эффект] Ваше сопротивление урону истекло."
BLUES_PHARMA.TRANS.PassiveHealing = "[Эффект] Ваше пассивное исцеление истекло."
BLUES_PHARMA.TRANS.SpeedJumpExpired = "[Эффект] Ваша скорость и ускорение прыжка истекли." 

BLUES_PHARMA.TRANS.DoubleTime = "[Эффект] Удвойте оставшееся время медицинских бустов, если они еще не были улучшены."

BLUES_PHARMA.TRANS.PillMarket = "Рынок таблеток"
BLUES_PHARMA.TRANS.SellPillHere = "Продайте таблетки здесь"

--Book related translations
BLUES_PHARMA.TRANS.BOOK = {}
BLUES_PHARMA.TRANS.BOOK.Pour = "Налейте следующие химикаты в стакан."
BLUES_PHARMA.TRANS.BOOK.PourComplete = "После завершения заливки поместите стакан на бунзеновскую горелку примерно на %s минут. Обязательно регулярно перемешивайте, чтобы предотвратить горение."
BLUES_PHARMA.TRANS.BOOK.CookComplete = "После завершения нагрева поместите стакан в морозильную камеру на %s минут, чтобы заморозить вещество."
BLUES_PHARMA.TRANS.BOOK.FreezeComplete = "После завершения замораживания вылейте содержимое в пресс для таблеток, чтобы напудрить порошкообразную жидкость в таблетку и разлить в бутылки."
BLUES_PHARMA.TRANS.BOOK.MiniTutorial1 = [[Добро пожаловать в это руководство для медиков. В этой книге вы найдете множество различных рецептов, которые помогут вам создать целый ряд фармацевтических препаратов, таких как: аспирин, стероиды и витамины. Нажмите стрелки внизу страницы, чтобы просмотреть содержимое книг. Вы также можете нажать: ESC, X или щелкнуть книгу, чтобы закрыть ее. Повеселись!]]
BLUES_PHARMA.TRANS.BOOK.MiniTutorial2 = [[Вы можете сделать любую сущность в вертикальном положении, используя SHIFT + E. Если вам нужно опорожнить стакан, вы можете сделать это, используя ALT + E. Нажмите E на химическом веществе, чтобы выбрать его, затем нажмите E на химическом стакане, чтобы вылить это химическое вещество в него.]]
