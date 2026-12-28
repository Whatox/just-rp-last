-- Pool RCD net strings
if not SERVER then return end
for _, n in ipairs({
    "RCD:Admin:Configuration",
    "RCD:Admin:Players",
    "RCD:Main:Client",
    "RCD:Main:Job",
    "RCD:Notification",
    "RCD:Tool:Action",
}) do util.AddNetworkString(n) end
