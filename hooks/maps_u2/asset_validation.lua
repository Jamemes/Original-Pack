-- Validate exact binary framing and canonical XML content. Windows Git
-- checkouts can convert LF to CRLF even though XML semantically does not
-- change. Accept only that harmless difference, not arbitrary file sizes.
if OriginalPackU2AssetValidation then return end
local V={}
OriginalPackU2AssetValidation=V
local function hex(s)
    return (s:gsub(".",function(c)return string.format("%02x",c:byte())end))
end
local function checksum(data)
    local a,b=1,0
    for i=1,#data do
        a=(a+data:byte(i))%65521
        b=(b+a)%65521
    end
    return b*65536+a
end
function V.check(path,row)
    local file=io.open(path,"rb")
    if not file then return false,"missing file" end
    if row[5] then
        local data=file:read("*a");file:close()
        if not data then return false,"unreadable XML" end
        local normalized=data:gsub("\r\n","\n")
        if hex(normalized:sub(1,4))~=row[4] or #normalized~=row[5]
            or checksum(normalized)~=row[6] then
            return false,"invalid XML (bytes "..#data..", normalized "..#normalized..", expected "..row[5]..")"
        end
        return true,#data~=row[3] and "line endings normalized" or nil
    end
    local h=file:read(4) or "";local size=file:seek("end");file:close()
    if size~=row[3] or hex(h)~=row[4] then
        return false,"invalid binary (bytes "..tostring(size)..", expected "..row[3]..")"
    end
    return true
end
