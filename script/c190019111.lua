-- The Blade Is Me - Bankai Awakening (190019111) -- Rush Duel Ritual Spell
-- Local material selection deliberately avoids the engine's sum-value
-- selector, which can error if a custom Level 0 card enters the group.
local s,id=GetID()
local RITUAL_ID=190019112
local REQUIRED_LEVEL=12
local ALLOW_GY=true
local TRUE_SHIKAI=190019102

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE|CATEGORY_TODECK)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

-- Interpret both possible Levels used by EFFECT_RITUAL_LEVEL.
-- A zero value contributes nothing and is never admitted as a material.
function s.levels(c,rc)
    if c:IsLocation(LOCATION_GRAVE) then
        if ALLOW_GY and c:IsCode(TRUE_SHIKAI) then return 8,0 end
        return 0,0
    end
    local raw=c:GetRitualLevel(rc)
    if type(raw)~="number" or raw<=0 then return 0,0 end
    local a=raw&0xffff
    local b=(raw>>16)&0xffff
    if a==0 then return b,0 end
    if a==b then b=0 end
    return a,b
end

function s.fieldmaterial(c,rc)
    if not c:IsMonster() or c:IsType(TYPE_TOKEN)
        or not c:IsCanBeRitualMaterial(rc) or not c:IsAbleToGrave() then return false end
    local a,b=s.levels(c,rc)
    return a>0 or b>0
end

function s.gymaterial(c,rc)
    return ALLOW_GY and c:IsCode(TRUE_SHIKAI) and c:IsMonster()
        and c:IsCanBeRitualMaterial(rc) and c:IsAbleToDeck()
end

function s.pool(tp,rc)
    local mg=Duel.GetMatchingGroup(s.fieldmaterial,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,rc)
    if ALLOW_GY then
        mg:Merge(Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gymaterial),tp,LOCATION_GRAVE,0,nil,rc))
    end
    return mg
end

-- Test all legal Level choices. The group must meet the threshold and
-- no selected material may be redundant for the chosen Level assignment.
function s.checklevels(values,i,total,smallest)
    if i>#values then
        return total>=REQUIRED_LEVEL and total-smallest<REQUIRED_LEVEL
    end
    local a,b=values[i][1],values[i][2]
    if a>0 and s.checklevels(values,i+1,total+a,math.min(smallest,a)) then return true end
    if b>0 and s.checklevels(values,i+1,total+b,math.min(smallest,b)) then return true end
    return false
end

function s.valid(sg,tp,rc)
    if #sg==0 then return false end
    local values={}
    local gy=0
    for c in aux.Next(sg) do
        if c:IsLocation(LOCATION_GRAVE) then
            gy=gy+1
            if not ALLOW_GY or gy>1 then return false end
        end
        local a,b=s.levels(c,rc)
        if a<=0 and b<=0 then return false end
        values[#values+1]={a,b}
    end
    if not s.checklevels(values,1,0,math.huge) then return false end
    local field=sg:Filter(Card.IsLocation,nil,LOCATION_MZONE)
    return Duel.GetLocationCountFromEx(tp,tp,field,rc)>0
end

function s.rescon(rc)
    return function(sg,e,tp,mg)
        -- A second GY material cannot become legal by adding more cards.
        if sg:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)>1 then return false,true end
        return s.valid(sg,tp,rc),false
    end
end

function s.ritfilter(c,e,tp)
    if not c:IsCode(RITUAL_ID) or not c:IsType(TYPE_RITUAL)
        or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) then return false end
    local mg=s.pool(tp,c)
    return #mg>0 and aux.SelectUnselectGroup(mg,e,tp,1,math.min(#mg,REQUIRED_LEVEL),s.rescon(c),0)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local rc=Duel.SelectMatchingCard(tp,s.ritfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
    if not rc then return end
    local mg=s.pool(tp,rc)
    if #mg==0 then return end
    local sg=aux.SelectUnselectGroup(mg,e,tp,1,math.min(#mg,REQUIRED_LEVEL),s.rescon(rc),1,tp,HINTMSG_TOGRAVE)
    if not sg or not s.valid(sg,tp,rc) then return end
    local grave=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
    local normal=sg-grave
    local used_gy=#grave>0
    rc:SetMaterial(sg)
    -- Rush Ritual Materials are sent from the hand/field, not Tributed.
    if #normal>0 and Duel.SendtoGrave(normal,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#normal then return end
    if used_gy and Duel.SendtoDeck(grave,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#grave then return end
    if Duel.GetLocationCountFromEx(tp,tp,nil,rc)<=0 then return end
    Duel.BreakEffect()
    if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)==0 then return end
    rc:CompleteProcedure()
    if used_gy then
        -- The original effect has no end-of-turn duration.
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(500)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        rc:RegisterEffect(e1)
    end
end
