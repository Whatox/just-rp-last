--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_towtruckdriverjob/lua/ch_tow_truck/shared/tow_config_lang.lua <
    > Callstack: addons/system_towtruckdriverjob/lua/autorun/towtruck_driver_initialize.lua:31 <
]]

-- I DO NOT ADVISE YOU TRY TO EDIT BELOW THIS LINE UNLESS YOU UNDERSTAND HOW THIS WORKS!
-- IF YOU WANT TO ADD A LANAGUE PLEASE OPEN A SUPPORT TICKET ON GMODSTORE.
-- I WILL HELP YOU WITH ANYTHING YOU NEED AND ADD THE LANGUAGE TO THE OFFICIAL SCRIPT.
CH_TowTruck.Config.Lang = CH_TowTruck.Config.Lang or {}
 
-- Tow Truck NPC
CH_TowTruck.Config.Lang["New position for the tow truck NPC has been succesfully set."] = {
    ["en"] = "New position for the tow truck NPC has been succesfully set.",
    ["fr"] = "Une nouvelle position pour le PNJ de la dépanneuse a été ajoutée avec succès.",
    ["da"] = "Ny position for bjærgningskøretøj NPC er blevet indstillet.",
    ["de"] = "Eine neue Position für den NPC des Abschleppwagens wurde erfolgreich hinzugefügt.",
    ["pl"] = "",
    ["ru"] = "Новая позиция для NPC эвакуатора была успешно установлена.",
    ["es"] = "Nueva posición para el NPC de Remolque colocada correctamente.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Kamyon NPC'sinin yeni pozisyonu ayarlandi.",
}
 
CH_TowTruck.Config.Lang["The NPC will respawn in 5 seconds. Move out the way."] = {
    ["en"] = "The NPC will respawn in 5 seconds. Move out the way.",
    ["fr"] = "Le PNJ va réappaître dans 5 secondes. Veuillez vous décaler.",
    ["da"] = "NPC respawner igen om 5 sekunder. Fjern dig.",
    ["de"] = "Der NPC wird in 5 Sekunden wieder erscheinen. Bitte treten sie zur Seite.",
    ["pl"] = "",
    ["ru"] = "NPC возродится через 5 секунд. Уйдите с дороги.",
    ["es"] = "El NPC reaparecerá en 5 segundos. Sal del camino.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "NPC 5 saniye sonra yeniden canlanicak. Yoldan cekilin.",
}
 
CH_TowTruck.Config.Lang["The NPC has been respawned."] = {
    ["en"] = "The NPC has been respawned.",
    ["fr"] = "Le PNJ a réapparu.",
    ["da"] = "NPC er blevet respawnet",
    ["de"] = "Der NPC ist wieder erschienen.",
    ["pl"] = "",
    ["ru"] = "NPC был возрожден.",
    ["es"] = "El NPC ha reaparecido.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "NPC yeniden canlandi.",
}
 
CH_TowTruck.Config.Lang["Only administrators can perform this action!"] = {
    ["en"] = "Only administrators can perform this action!",
    ["fr"] = "Seuls les administrateurs peuvent exécuter cette action!",
    ["da"] = "Kun administratorer kan udføre denne handling!",
    ["de"] = "Nur die Administratoren können diese Aktion ausführen!",
    ["pl"] = "",
    ["ru"] = "Только администраторы могут выполнить это действие!",
    ["es"] = "¡Sólo los administradores pueden ejecutar ese comando!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Sadece yetkililer bu aksiyonu gerceklestirebilir!",
}
 
CH_TowTruck.Config.Lang["Only tow truck drivers can access this NPC!"] = {
    ["en"] = "Only tow truck drivers can access this NPC!",
    ["fr"] = "Seuls les dépanneurs peuvent accéder à ce PNJ!",
    ["da"] = "Kun mekanikere har adgang til denne NPC!",
    ["de"] = "Nur die Abschleppdienst Fahrer können diesen NPC benutzen!",
    ["pl"] = "",
    ["ru"] = "Только водители эвакуатора могут пользоваться этим NPC!",
    ["es"] = "¡Sólo los remolcadores pueden acceder a este NPC!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Sadece cekici suruculeri bu NPC'ye erisebilir",
}
 
-- Tow Functions
CH_TowTruck.Config.Lang["New position for the tow truck has been successfully set. The new position is now in effect!"] = {
    ["en"] = "New position for the tow truck has been successfully set. The new position is now in effect!",
    ["fr"] = "Une nouvelle position pour les dépanneuses a été ajoutée avec succès. La nouvelle position prend désormais effet!",
    ["da"] = "Ny position til bugsering er indstillet med succes. Den nye position er nu i kraft",
    ["de"] = "Eine neue Position für die Abschleppwagen wurde erfolgreich hinzugefügt. Sie ist ab jetzt wirksam.",
    ["pl"] = "",
    ["ru"] = "Новая позиция для эвакуатора была успешно установлена. Новая позиция сейчас в силе!",
    ["es"] = "Nueva posición para la grúa colocada correctamente. La nueva posición ya está funcionando.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekicinin yeni pozisyonu basariyla ayarlandi. Artik yeni pozisyon kullanilacak.",
}
 
CH_TowTruck.Config.Lang["You are not allowed to do this as a"] = {
    ["en"] = "You are not allowed to do this as a",
    ["fr"] = "Vous n'êtes pas autorisé à faire ceci en tant que",
    ["da"] = "Du må ikke gøre dette som en",
    ["de"] = "Es ist Ihnen nicht erlaubt dies zu machen als",
    ["pl"] = "",
    ["ru"] = "Вам не разрешено делать это за",
    ["es"] = "No tienes permiso de hacer esto como un",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Bunu su sekilde yapamazsiniz",
}
 
CH_TowTruck.Config.Lang["You already own a tow truck!"] = {
    ["en"] = "You already own a tow truck!",
    ["fr"] = "Vous possédez déjà une dépanneuse!",
    ["da"] = "Du ejer allerede en bugserings bil",
    ["de"] = "Sie besitzen schon einen Abschleppwagen!",
    ["pl"] = "",
    ["ru"] = "У вас уже есть эвакуатор!",
    ["es"] = "¡Ya eres dueño de una grúa!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Zaten bir cekiciye sahipsin!",
}
 
CH_TowTruck.Config.Lang["The limitation of maximum tow trucks has been reached!"] = {
    ["en"] = "The limitation of maximum tow trucks has been reached!",
    ["fr"] = "La limite maximale de dépanneuses à été atteinte!",
    ["da"] = "Begrænsningen af maksimale bugserings bil er nået",
    ["de"] = "Die maximale Limit von Abschleppwagen wurde erreicht!",
    ["pl"] = "",
    ["ru"] = "Максимальное количество эвакуаторов достигнуто!",
    ["es"] = "¡El límite de grúas fue alcazando!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cikarilabilecek maksimum cekici sayisina ulastin!",
}
 
CH_TowTruck.Config.Lang["You have successfully retrieved a tow truck!"] = {
    ["en"] = "You have successfully retrieved a tow truck!",
    ["fr"] = "Vous avez récupéré une dépanneuse avec succès!",
    ["da"] = "Du har med succes hentet en bugserings bil",
    ["de"] = "Sie haben erfolgreich einen Abschleppwagen genommen!",
    ["pl"] = "",
    ["ru"] = "Вы успешно получили эвакуатор!",
    ["es"] = "Has retirado una grúa correctamente.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekiciyi basariyla aldin!",
}
 
CH_TowTruck.Config.Lang["Your tow truck has been removed!"] = {
    ["en"] = "Your tow truck has been removed!",
    ["fr"] = "Votre dépanneuse a été supprimée!",
    ["da"] = "Din bugserings bil er blevet fjernet!",
    ["de"] = "Ihr Abschleppwagen wurde entfernt!",
    ["pl"] = "",
    ["ru"] = "Ваш эвакуатор был удален!",
    ["es"] = "¡Tu grúa ha sido removida!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekicin kaldirildi!",
}
 
CH_TowTruck.Config.Lang["You don't have a tow truck!"] = {
    ["en"] = "You don't have a tow truck!",
    ["fr"] = "Vous n'avez pas de dépanneuse!",
    ["da"] = "Du har ikke nogen bugserings bil",
    ["de"] = "Sie haben kein Abschleppwagen!",
    ["pl"] = "",
    ["ru"] = "У вас нет эвакуатора!",
    ["es"] = "¡No tienes una grúa!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Bir cekiciye sahip degilsin!",
}
 
CH_TowTruck.Config.Lang["You are too far away from the vehicle to place a fine."] = {
    ["en"] = "You are too far away from the vehicle to place a fine.",
    ["fr"] = "Vous êtes trop éloigné du véhicule pour lui mettre une amende.",
    ["da"] = "Du er for langt væk fra bilen for at give en bøde",
    ["de"] = "Sie sind zu weit von dem Fahrzeug entfernt um eine Strafe zu errichten.",
    ["pl"] = "",
    ["ru"] = "Вы слишком далеко от машины, чтобы оштрафовать.",
    ["es"] = "Estás muy lejos del vehículo para poner una multa.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Araca ceza yazmak icin cok uzaksin.",
}
 
CH_TowTruck.Config.Lang["This vehicle has already been marked as successfully towed."] = {
    ["en"] = "This vehicle has already been marked as successfully towed.",
    ["fr"] = "Le véhicule a déjà été signalé comme remorqué avec succès.",
    ["da"] = "Dette køretøj er allerede markeret bugseret",
    ["de"] = "Dieses Fahrzeug wurde bereits als erfolgreich abgeschleppt anerkannt.",
    ["pl"] = "",
    ["ru"] = "Этот автомобиль уже был отмечен как успешно отбуксированный.",
    ["es"] = "Este vehículo ya fue marcado como remolcado correctamente.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Arac basariyla cekildi olarak isaretlendi.",
}
 
CH_TowTruck.Config.Lang["It's not possible to fine your own vehicle!"] = {
    ["en"] = "It's not possible to fine your own vehicle!",
    ["fr"] = "Il n'est pas possible de mettre une amende à votre propre véhicule!",
    ["da"] = "Det er ikke muligt give din egen bil en bøde!",
    ["de"] = "Es ist nicht möglich eine Strafe auf Ihr eigenes Fahrzeug zu errichten.",
    ["pl"] = "",
    ["ru"] = "Невозможно оштрафовать свой автомобиль!",
    ["es"] = "¡No es posible hacerte una multa a tí mismo!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Kendi aracina ceza yazamazsin!",
}
 
CH_TowTruck.Config.Lang["Your vehicle has been towed."] = {
    ["en"] = "Your vehicle has been towed.",
    ["fr"] = "Votre véhicule a été remorqué.",
    ["da"] = "Din bil er blevet bugseret.",
    ["de"] = "Ihr Fahrzeug wurde abgeschleppt.",
    ["pl"] = "",
    ["ru"] = "Ваш автомобиль был отбуксирован.",
    ["es"] = "Tu vehículo fue remolcado.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Aracin cekildi",
}
 
CH_TowTruck.Config.Lang["You can pick it up free of charge."] = {
    ["en"] = "You can pick it up free of charge.",
    ["fr"] = "Vous pouvez le récupérer gratuitement.",
    ["da"] = "Du kan hente den gratis.",
    ["de"] = "Sie können es um sonst entnehmen.",
    ["pl"] = "",
    ["ru"] = "Вы можете забрать его бесплатно.",
    ["es"] = "Puedes recuperar tu vehículo sin ningún cargo",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Ucretsiz olarak alabilirsiniz.",
}
 
CH_TowTruck.Config.Lang["You can pick it up for"] = {
    ["en"] = "You can pick it up for",
    ["fr"] = "Vous pouvez le récupérer pour",
    ["da"] = "Du kan hente den for",
    ["de"] = "Sie können es entnehmen für",
    ["pl"] = "",
    ["ru"] = "Вы можете забрать его за",
    ["es"] = "Puedes recuperarlo por",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Su kadara geri alabilirsiniz",
}
 
CH_TowTruck.Config.Lang["The location of your vehicle has been marked on the map!"] = {
    ["en"] = "The location of your vehicle has been marked on the map!",
    ["fr"] = "La localisation de votre véhicule a été marquée sur la carte!",
    ["da"] = "Placeringen af dit køretøj er markeret på mappet",
    ["de"] = "Die Lage Ihres Fahrzeuges wurde auf der Karte markiert!",
    ["pl"] = "",
    ["ru"] = "Местонахождение вашего автомобиля было отмечено на карте!",
    ["es"] = "¡La localización de tu vehículo se marcó en tu mapa!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Aracinizin konumu haritada isaretlendi!",
}
 
-- Paying Fines
CH_TowTruck.Config.Lang["has paid a fine of"] = { -- player x has paid a fine of $x
    ["en"] = "has paid a fine of",
    ["fr"] = "a payé une amende de",
    ["da"] = "har betalt en bøde på",
    ["de"] = "hat eine Strafe bezahlt von",
    ["pl"] = "",
    ["ru"] = "заплатил штраф",
    ["es"] = "ha pagado una multa de",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "adli kisi cezasini su kadara odedi",
}

CH_TowTruck.Config.Lang["The money has been added to your wallet."] = {
    ["en"] = "The money has been added to your wallet.",
    ["fr"] = "L'argent a été ajouté à votre compte.",
    ["da"] = "Pengene er overført til dig som Bonus.",
    ["de"] = "Das Geld wurde auf ihr Konto überwiesen.",
    ["pl"] = "",
    ["ru"] = "Деньги были добавлены в ваш кошелек.",
    ["es"] = "El dinero fue añadido a tu billetera.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Para cuzdaniniza eklendi.",
}
 
CH_TowTruck.Config.Lang["You cannot afford to pay your tow fine of"] = {
    ["en"] = "You cannot afford to pay your tow fine of",
    ["fr"] = "Vous ne pouvez pas vous permettre de payer les frais de remorquage de",
    ["da"] = "Du har ikke råd til betale bugserings omkostningerne på",
    ["de"] = "Sie können sich die Strafe des Abschleppdienst nicht leisten, denn sie ist von ",
    ["pl"] = "",
    ["ru"] = "Вы не можете позволить себе оплатить штраф в размере",
    ["es"] = "No tienes dinero suficiente para pagar tu multa de",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cezayi odeyecek paraniz yok",
}
 
CH_TowTruck.Config.Lang["You have paid your tow fine of"] = {
    ["en"] = "You have paid your tow fine of",
    ["fr"] = "Vous avez payé vos frais de remorquage de",
    ["da"] = "Du har betalt din bugserings bøde på",
    ["de"] = "Sie haben die Strafe des Abschleppdienstes bezahlt, sie war von",
    ["pl"] = "",
    ["ru"] = "Вы оплатили штраф в размере",
    ["es"] = "Has pagado tu multa de",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cezanizi odediniz",
}
 
CH_TowTruck.Config.Lang["Your vehicle is now usable again."] = {
    ["en"] = "Your vehicle is now usable again.",
    ["fr"] = "Votre véhicule est désormais de nouveau utilisable.",
    ["da"] = "Dit køretøj er nu køre klar igen.",
    ["de"] = "Sie können Ihr Fahrzeug nun erneut benutzen.",
    ["pl"] = "",
    ["ru"] = "Ваш автомобиль снова пригоден для использования.",
    ["es"] = "Tu vehículo ya está disponible para ser usado.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Aracinizi kullanabilirsiniz.",
}
 
-- Tow Truck Notify/Towing Vehicles
CH_TowTruck.Config.Lang["Back up in front of vehicles and press RIGHT MOUSE to attach/unattach the hook."] = {
    ["en"] = "Back up in front of vehicles and press RIGHT MOUSE to attach/unattach the hook.",
    ["fr"] = "Garez-vous en face des véhicules et appuyez sur CLIC DROIT pour attacher/détacher le crochet.",
    ["da"] = "Bak op til fronten på et køretøj og tryk på venstre musseknap for at trække/slippe køretøjet",
    ["de"] = "Parken sie vor den Fahrzeugen und drücken sie auf RECHTSKLICK um den Hänkeln anzubringen/abzunehmen.",
    ["pl"] = "",
    ["ru"] = "Сядьте назад перед автомобилями и нажмите ПРАВУЮ МЫШЬ, чтобы прикрепить/отсоединить крюк.",
    ["es"] = "Ponte detrás del vehículo que quieras remolcar y usar CLICK DERECHO para poner/sacar el gancho",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Aracin onune gecin ve SAG TIKA basarak kancayi takip/cikarin.",
}
 
CH_TowTruck.Config.Lang["This vehicle has an unpaid fine. Pay the fine to access the vehicle!"] = {
    ["en"] = "This vehicle has an unpaid fine. Pay the fine to access the vehicle!",
    ["fr"] = "Ce véhicule a une amende non payée. Payez cette amende pour avoir accès au véhicule!",
    ["da"] = "Dette køretøj har ubetalte bøder, betal dem før du får adgang til bilen!",
    ["de"] = "Dieses Fahrzeug hat eine nicht bezahlte Strafe. Bezahlen sie diese um an das Fahrzeug ranzukommen!",
    ["pl"] = "",
    ["ru"] = "Этот автомобиль имеет неоплаченный штраф. Заплатите штраф чтобы получить доступ к автомобилю!",
    ["es"] = "Este vehículo tiene una multa sin pagar ¡Paga la multa para tener acceso a este!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Bu arac cezasini odemedi. Cezayi odeyerek araca ulasim saglayin!",
}
 
CH_TowTruck.Config.Lang["There is no vehicle behind the tow truck!"] = {
    ["en"] = "There is no vehicle behind the tow truck!",
    ["fr"] = "Il n'y a pas de véhicule derrière la dépanneuse!",
    ["da"] = "Der ingen bil bag bugserings bilen",
    ["de"] = "Es gibt kein Fahrzeug hinter den Abschleppwagen!",
    ["pl"] = "",
    ["ru"] = "За эвакуатором нет машины!",
    ["es"] = "¡No hay vehículo detrás de tu grúa!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekicinin arkasinda hic arac yok!",
}
 
CH_TowTruck.Config.Lang["You are not allowed to tow this vehicle!"] = {
    ["en"] = "You are not allowed to tow this vehicle!",
    ["fr"] = "Vous n'êtes pas autorisé à remorquer ce véhicule!",
    ["da"] = "Du må ikke bugsere dette køretøj!",
    ["de"] = "Es ist Ihnen nicht erlaubt, dieses Fahrzeug abzuschleppen!",
    ["pl"] = "",
    ["ru"] = "Вы не можете буксировать этот автомобиль!",
    ["es"] = "¡No tienes permiso de remolcar este vehículo!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Bu araci cekemezsiniz!",
}
 
CH_TowTruck.Config.Lang["Vehicle successfully attached!"] = {
    ["en"] = "Vehicle successfully attached!",
    ["fr"] = "Véhicule attaché avec succès!",
    ["da"] = "Køretøjet er koblet på med succes!",
    ["de"] = "Fahrzeug erfolgreich angebracht!",
    ["pl"] = "",
    ["ru"] = "Автомобиль успешно прикреплен!",
    ["es"] = "¡Vehículo enganchado correctamente!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Arac cekicinize baglandi.",
}
 
CH_TowTruck.Config.Lang["Vehicle successfully unattached!"] = {
    ["en"] = "Vehicle successfully unattached!",
    ["fr"] = "Véhicule détaché avec succès!",
    ["da"] = "Køretøjet er frakoblet med succes!",
    ["de"] = "Fahrzeug erfolgreich abgenommen!",
    ["pl"] = "",
    ["ru"] = "Автомобиль успешно отсоединён!",
    ["es"] = "¡Vehículo desenganchado correctamente!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Aracin baglantisi koparildi.",
}
 
CH_TowTruck.Config.Lang["You must be looking at a tow truck to attach nearby vehicles!"] = {
    ["en"] = "You must be looking at a tow truck to attach nearby vehicles!",
    ["fr"] = "Vous devez regarder la dépanneuse pour attacher les véhicules à proximité!",
    ["da"] = "Du skal kigge på en bugserings bil for koble biler i nærheden på!",
    ["de"] = "Sie müssen den Abschleppwagen anschauen, um die Fahrzeuge, die in der Nähe sind anzubringen!",
    ["pl"] = "",
    ["ru"] = "Вы должны смотреть на эвакуатор, чтобы прикрепить близлежащие транспортные средства!",
    ["es"] = "¡Tienes que estar mirando a la grúa para enganchar vehículos cercanos!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Yakindaki araclari cekmek icin cekiciye bakmaniz lazim!",
}
 
CH_TowTruck.Config.Lang["You are too far away from the vehicle to open the fine menu."] = {
    ["en"] = "You are too far away from the vehicle to open the fine menu.",
    ["fr"] = "Vous êtes trop éloigné du véhicule pour ouvrir le menu des amendes.",
    ["da"] = "Du er for langt væk fra bilen til åbne bøde menuen.",
    ["de"] = "Sie sind von dem Fahrzeug zu weit entfernt, um das Menü der Strafen zu öffnen.",
    ["pl"] = "",
    ["ru"] = "Вы слишком далеко от транспортного средства, чтобы открыть меню штрафов.",
    ["es"] = "Estás demasiado lejos del vehículo para abrir el menú de multas.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Ceza menusunu acmak icin aractan cok uzaksiniz.",
}
 
CH_TowTruck.Config.Lang["This vehicle has no owner!"] = {
    ["en"] = "This vehicle has no owner!",
    ["fr"] = "Ce véhicule n'a pas de propriétaire!",
    ["da"] = "Dette køretøj har ingen ejer!",
    ["de"] = "Dieses Fahrzeug hat kein Besitzer!",
    ["pl"] = "",
    ["ru"] = "У этого автомобиля нет владельца!",
    ["es"] = "¡Este vehículo no tiene dueño!",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Bu aracin sahibi yok!",
}
 
CH_TowTruck.Config.Lang["To tow: Park your tow truck in front of victims car.\nThen left click on the back of your tow truck.\nDo the same to un-attach vehicle again.\nTo mark towed: Right click on the vehicle to open menu."] = {
    ["en"] = "To tow: Park your tow truck in front of victims car.\nThen left click on the back of your tow truck.\nDo the same to un-attach vehicle again.\nTo mark towed: Right click on the vehicle to open menu.",
    ["fr"] = "Pour remorquer: Garez vous en face du véhicule des victimes.\nEnsuite, appuyez sur clic gauche sur l'arrière de votre dépanneuse.\nFaites la même chose pour détacher le véhicule à nouveau.\nPour marquer comme remorqué: Clic droit sur le véhicule pour ouvrir le menu.",
    ["da"] = "For at slæbe: Parkere din kranvogn foran bilen.\nSå venstre klik på bagsiden af din bjærgningskøretøj.\nGør det samme at frakoble køretøjet igen.\nFor markere bugseret:. Højreklik på køretøjet til åbne menuen.",
    ["de"] = "Zum Abschleppen: Parken sie vor dem Fahrzeug des Opfers.\nDann klicken sie auf linksklick auf dem hinteren Teil Ihres Abschleppwagens.\nMachen sie dasselbe um den Hänkeln erneut abzunehmen.\nUm als abgeschleppt zu markieren: Rechtsklick auf das Fahrzeug um das Menü zu öffnen.",
    ["pl"] = "",
    ["ru"] = "Для буксировки: припаркуйте свой эвакуатор перед автомобилем жертвы.\nЗатем щелкните левой кнопкой мыши на задней части вашего эвакуатора.\nСделайте то же самое, чтобы снова отсоединить автомобиль.\nЧтобы пометить буксируемое транспортное средство: Щелкните правой кнопкой мыши на автомобиле, чтобы открыть меню.",
    ["es"] = "Para remolcar: Estaciona tu grúa delante del vehículo de la persona que rompió la ley.\nLuego haz click izquierdo en la parte trasera de tu grúa.\nHaz lo mismo para desengancharlo de vuelta.\nPara marcarlo como remolcado: Click derecho en el vehículo para abrir el menú.",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekiciyi kurbanin aracinin onune cekin.\nSonra cekicinin arkasina sol tik ile tiklayin.\nAyni manevra ile arac ile baglantiyi kesebilirsiniz.\nCekili araci isaretlemek icin: Sag tik ile araca tiklayip menuyu acin.",
}

CH_TowTruck.Config.Lang["Tower Equipment"] = {
    ["en"] = "Tower Equipment",
    ["fr"] = "Outil de remorquage",
    ["da"] = "Bugserings Udstyr",
    ["de"] = "Abschleppzeug",
    ["pl"] = "",
    ["ru"] = "Крюк",
    ["es"] = "Equipamiento de Remolcado",
    ["pt"] = "",
    ["cn"] = "",
	["tr"] = "Cekme Aleti",
}
 
--[[
CH_TowTruck.Config.Lang[""] = {
    ["en"] = "",
    ["fr"] = "",
    ["da"] = "",
    ["de"] = "",
    ["pl"] = "",
    ["ru"] = "",
    ["es"] = "",
    ["pt"] = "",
    ["cn"] = "",
    ["tr"] = "",
}
--]]
