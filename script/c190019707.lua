-- Shooting Stardust Accelerator Zero
-- Dawn of Destruction Zero | TCG/OCG custom | 190019707
local s,id=GetID()
s.listed_series={0xa3}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
    -- Alternative Synchro Summon using 2 Level 0 monsters in the GY.
    local p=Effect.CreateEffect(c)
    p:SetDescription(aux.Stringid(id,0))
    p:SetType(EFFECT_TYPE_FIELD)
    p:SetCode(EFFECT_SPSUMMON_PROC)
    p:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_IGNORE_IMMUNE)
    p:SetRange(LOCATION_EXTRA)
    p:SetCondition(s.altcon)
    p:SetTarget(s.alttg)
    p:SetOperation(s.altop)
    p:SetValue(SUMMON_TYPE_SYNCHRO)
    c:RegisterEffect(p)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,1))
    e:SetCategory(CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON)
    e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    e:SetProperty(EFFECT_FLAG_DELAY)
    e:SetCode(EVENT_SPSUMMON_SUCCESS)
    e:SetCountLimit(1,id)
    e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
    e:SetTarget(s.drawtg)
    e:SetOperation(s.drawop)
    c:RegisterEffect(e)
    local q=Effect.CreateEffect(c)
    q:SetDescription(aux.Stringid(id,2))
    q:SetCategory(CATEGORY_SPECIAL_SUMMON)
    q:SetType(EFFECT_TYPE_QUICK_O)
    q:SetCode(EVENT_FREE_CHAIN)
    q:SetRange(LOCATION_MZONE)
    q:SetCountLimit(1,{id,1})
    q:SetCondition(s.quickcon)
    q:SetTarget(s.quicktg)
    q:SetOperation(s.quickop)
    c:RegisterEffect(q)
end
function s.altfilter(c,tuner)
    return c:IsMonster() and c:HasLevel() and c:GetLevel()==0
        and c:IsType(TYPE_TUNER)==tuner and c:IsAbleToRemoveAsCost()
        and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
end
function s.altcon(e,c,must,mg,min,max)
    if not c then return true end
    -- This route cannot satisfy a different effect demanding an on-field material.
    if must or mg then return false end
    if (min and min>2) or (max and max>0 and max<2) then return false end
    local tp=c:GetControler()
    return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
        and Duel.IsExistingMatchingCard(s.altfilter,tp,LOCATION_GRAVE,0,1,nil,true)
        and Duel.IsExistingMatchingCard(s.altfilter,tp,LOCATION_GRAVE,0,1,nil,false)
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,chk,c,must,mg,min,max)
    if chk==0 then return s.altcon(e,c,must,mg,min,max) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.altfilter,tp,LOCATION_GRAVE,0,1,1,nil,true)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g2=Duel.SelectMatchingCard(tp,s.altfilter,tp,LOCATION_GRAVE,0,1,1,nil,false)
    if #g~=1 or #g2~=1 then return false end
    g:Merge(g2)
    g:KeepAlive()
    e:SetLabelObject(g)
    return true
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    c:SetMaterial(g)
    Duel.Remove(g,POS_FACEUP,REASON_COST|REASON_MATERIAL|REASON_SYNCHRO)
    g:DeleteGroup()
end
function s.revivefilter(c,e,tp)
    return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO) and c:GetLevel()==8
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
    Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.drawop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
        and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    end
end
function s.quickcon(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    return ph==PHASE_MAIN1 or ph==PHASE_MAIN2 or ph==PHASE_BATTLE_START
        or ph==PHASE_BATTLE_STEP or ph==PHASE_BATTLE
end
function s.synfilter(c,mat)
    return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(mat)
end
function s.quicktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e:GetHandler()) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.quickop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tc=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,c):GetFirst()
    if tc then Duel.SynchroSummon(tp,tc,c) end
end
