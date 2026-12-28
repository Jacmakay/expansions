-- Harbinger of Destruction Dawn - Sovereign Beyond Fate
-- Card ID: 190019495 (keeps existing Terminus at 190019499)
-- LIGHT / Galaxy / Effect / Level 0 / ATK 4000 / DEF 4000
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019495,slot))
 return e
end
local DAWN=190019199 -- Dawn - The Fallen Destruction
s.listed_names={DAWN}

function s.initial_effect(c)
    -- Permit genuine Level 0 rather than the core's usual minimum of 1.
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SET_AVAILABLE)
    e0:SetCode(EFFECT_ALLOW_NEGATIVE)
    e0:SetRange(LOCATION_DECK|LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE|LOCATION_REMOVED)
    c:RegisterEffect(e0)
    local e0lv=e0:Clone()
    e0lv:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    e0lv:SetValue(0)
    c:RegisterEffect(e0lv)
    -- Name becomes Dawn - The Fallen Destruction on field or in GY.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e1:SetCode(EFFECT_CHANGE_CODE)
    e1:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
    e1:SetValue(DAWN)
    c:RegisterEffect(e1)
    -- Special Summon procedure from the hand, not an activated effect.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_SPSUMMON_PROC)
    e2:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e2:SetRange(LOCATION_HAND)
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)
    -- Opponent's face-up monsters become Level 0 while this card is face-up.
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_ALLOW_NEGATIVE)
    e4:SetRange(LOCATION_MZONE)
    e4:SetTargetRange(0,LOCATION_MZONE)
    e4:SetTarget(s.lvtarget)
    c:RegisterEffect(e4)
    local e5=e4:Clone()
    e5:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    e5:SetValue(0)
    c:RegisterEffect(e5)
    -- Cannot be destroyed by opponent's card effects.
    local e6=Effect.CreateEffect(c)
    e6:SetType(EFFECT_TYPE_SINGLE)
    e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e6:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e6:SetRange(LOCATION_MZONE)
    e6:SetValue(s.indval)
    c:RegisterEffect(packProtectionHint(e6))
    -- Rush Duel: once per turn per face-up instance.
    local e7=Effect.CreateEffect(c)
    e7:SetDescription(aux.Stringid(id,0))
    e7:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
    e7:SetType(EFFECT_TYPE_IGNITION)
    e7:SetRange(LOCATION_MZONE)
    e7:SetCountLimit(1)
    e7:SetCost(s.cost)
    e7:SetTarget(s.target)
    e7:SetOperation(s.operation)
    c:RegisterEffect(e7)
end

function s.lvtarget(e,c)
    return c:IsFaceup() and c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK)
end
function s.indval(e,re,rp)
    return rp==1-e:GetHandlerPlayer()
end
function s.spcostfilter(c,tp)
    return c:IsFaceup() and c:IsCode(DAWN) and c:IsAbleToGraveAsCost()
        and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
    if c==nil then return true end
    if not c:IsLocation(LOCATION_HAND) then return false end
    local tp=c:GetControler()
    return Duel.IsExistingMatchingCard(s.spcostfilter,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    local g=Duel.GetMatchingGroup(s.spcostfilter,tp,LOCATION_MZONE,0,nil,tp)
    if #g==0 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local sg=g:Select(tp,1,1,nil)
    if #sg==0 then return false end
    sg:KeepAlive()
    e:SetLabelObject(sg)
    return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    Duel.SendtoGrave(g,REASON_COST)
    g:DeleteGroup()
end

-- Original Level 0 is read as 0 in the GY. Exclude non-Level monster types.
function s.haslevel(c,...)
    if not c:IsMonster() or c:IsType(TYPE_XYZ|TYPE_LINK) then return false end
    local lv=c:GetLevel()
    for _,n in ipairs({...}) do
        if lv==n then return true end
    end
    return false
end
function s.costfilter(c)
    return s.haslevel(c,0,1,9,11)
        and (c:IsAbleToDeckAsCost()
            or (c:IsType(TYPE_FUSION|TYPE_RITUAL)
                and c.IsAbleToExtraAsCost and c:IsAbleToExtraAsCost()))
end
function s.revivefilter(c,e,tp)
    return s.haslevel(c,0,1,9,11) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.shufflefilter(c)
    return c:IsFaceup() and s.haslevel(c,0) and c:IsAbleToDeck()
end
function s.canlook(tp)
    return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0
        or Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_ONFIELD,1,nil)
end
function s.canshuffle(tp)
    return Duel.IsExistingMatchingCard(s.shufflefilter,tp,0,LOCATION_MZONE,1,nil)
end
function s.canrevive(e,tp,exclude)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
    local g=Duel.GetMatchingGroup(s.revivefilter,tp,LOCATION_GRAVE,0,nil,e,tp)
    if exclude then g:Sub(exclude) end
    return #g>0
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_GRAVE,0,nil)
    if #g<2 then return false end
    -- Do not let the cost remove every legal revival target when no other option is legal.
    local other=s.canlook(tp) or s.canshuffle(tp)
    local function valid(sg)
        return other or s.canrevive(e,tp,sg)
    end
    if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,valid,0) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local sg=aux.SelectUnselectGroup(g,e,tp,2,2,valid,1,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return s.canrevive(e,tp) or s.canlook(tp) or s.canshuffle(tp) end
    Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,2,1-tp,LOCATION_MZONE)
end
function s.apply(e,tp,n)
    if n==1 then
        if not s.canrevive(e,tp) then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,s.revivefilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    elseif n==2 then
        local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
        g:Merge(Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_ONFIELD,nil))
        if #g>0 then Duel.ConfirmCards(tp,g) end
    elseif n==3 then
        if not s.canshuffle(tp) then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
        local g=Duel.SelectMatchingCard(tp,s.shufflefilter,tp,0,LOCATION_MZONE,1,2,nil)
        if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
    end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local used={}
    for step=1,2 do
        local options,indices={},{}
        local available={s.canrevive(e,tp),s.canlook(tp),s.canshuffle(tp)}
        for i=1,3 do
            if not used[i] and available[i] then
                options[#options+1]=aux.Stringid(id,i)
                indices[#indices+1]=i
            end
        end
        if #options==0 then break end
        if step==2 and not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then break end
        local choice=indices[Duel.SelectOption(tp,table.unpack(options))+1]
        used[choice]=true
        s.apply(e,tp,choice)
    end
end
