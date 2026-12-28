


-- Профессии, которые считаются админскими
-- Нужно для подсчета онлайна
rAdminDb.adminJobs = {
    [TEAM_ADMIN] = true, 
}

-- Юзергруппы, которые считаются админскими
-- Эти группы будут выводиться в меню
rAdminDb.adminRanks = {
    ['helper'] = true,
    ['moderator'] = true,
    ['admin'] = true,
    ['st-admin'] = true,
    ['zam-curator'] = true,
    ['curator'] = true,
    ['gl-admin'] = true,
    ['global-admin'] = true,
    ['root'] = true,
}

-- Команда bAdmin, по которой будет открываться меню
rAdminDb.command = 'watch'




