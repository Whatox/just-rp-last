-- network strings for the pharmacy addon (server half was missing)
for _, n in ipairs({
    "BLUES_PHARMA_BEAKER_CONTENTS_ALL",
    "BLUES_PHARMA_BEAKER_CONTENTS",
    "BLUES_PHARMA_POUR",
    "BLUES_PHARMA_SELECT",
    "BLUES_PHARMA_OPEN_BOOK",
    "BLUES_PHARMA_OPEN_MEASURE",
}) do util.AddNetworkString(n) end

net.Receive("BLUES_PHARMA_BEAKER_CONTENTS_ALL", function(_, ply)
    local t = {}
    for _, e in ipairs(ents.FindByClass("bp_beaker")) do
        t[#t + 1] = { e, e.BPContents or "" }
    end
    net.Start("BLUES_PHARMA_BEAKER_CONTENTS_ALL")
    net.WriteTable(t)
    net.Send(ply)
end)
