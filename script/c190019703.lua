-- Stardust Synchron of Zero Destruction
-- Dawn of Destruction Zero | TCG/OCG custom | 190019703
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_series={0xa3,SET_SHOOTING}
s.listed_names={44508094}
function s.initial_effect(c)
    s.setzero(c,LOCATION_GRAVE)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_QUICK_O)
    a:SetCode(EVENT_FREE_CHAIN)
    a:SetRange(LOCATION_HAND|LOCATION_GRAVE)
    a:SetCountLimit(1,id)
    a:SetCondition(s.spcon)
    a:SetCost(s.spcost)
    a:SetTarget(s.sptg)
    a:SetOperation(s.spop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_SPECIAL_SUMMON)
    b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    b:SetProperty(EFFECT_FLAG_DELAY)
    b:SetCode(EVENT_SUMMON_SUCCESS)
    b:SetCountLimit(1,{id,1})
    b:SetTarget(s.revtg)
    b:SetOperation(s.revop)
    c:RegisterEffect(b)
    local b2=b:Clone()
    b2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(b2)
    local d=Effect.CreateEffect(c)
    d:SetDescription(aux.Stringid(id,2))
    d:SetCategory(CATEGORY_SPECIAL_SUMMON)
    d:SetType(EFFECT_TYPE_QUICK_O)
    d:SetCode(EVENT_FREE_CHAIN)
    d:SetRange(LOCATION_MZONE)
    d:SetCountLimit(1,{id,2})
    d:SetCondition(s.syncon)
    d:SetTarget(s.syntg)
    d:SetOperation(s.synop)
    c:RegisterEffect(d)
    local f=Effect.CreateEffect(c)
    f:SetDescription(aux.Stringid(id,3))
    f:SetCategory(CATEGORY_DRAW|CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_DESTROY)
    f:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    f:SetCode(EVENT_BE_MATERIAL)
    f:SetProperty(EFFECT_FLAG_DELAY)
    f:SetCountLimit(1,{id,3})
    f:SetCondition(s.matcon)
    f:SetTarget(s.mattg)
    f:SetOperation(s.matop)
    c:RegisterEffect(f)
end
-- Non-positive levels require an explicit EFFECT_ALLOW_NEGATIVE in ocgcore.
function s.setzero(c,range)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
    e:SetRange(range)
    e:SetCode(EFFECT_ALLOW_NEGATIVE)
    e:SetValue(1)
    c:RegisterEffect(e)
    local e2=e:Clone()
    e2:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    e2:SetValue(0)
    c:RegisterEffect(e2)
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.family(c)
    return c:IsSetCard(0xa3) or s.shooting(c)
        or c:IsCode(190019702,190019703,190019705)
end
function s.mentions(c)
    return c:ListsCode(44508094)
end

function s.ds(c)
    return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
        or Duel.IsExistingMatchingCard(s.ds,tp,LOCATION_MZONE,0,1,nil)
end
function s.relfilter(c,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
        and Duel.GetMZoneCount(tp,c,tp)>0
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if e:GetHandler():IsLocation(LOCATION_HAND) then
        if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
        return
    end
    if chk==0 then return Duel.CheckReleaseGroupCost(tp,s.relfilter,1,1,false,nil,nil,tp) end
    local g=Duel.SelectReleaseGroupCost(tp,s.relfilter,1,1,false,nil,nil,tp)
    Duel.Release(g,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return aux.NecroValleyFilter(Card.IsCanBeSpecialSummoned)(e:GetHandler(),e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,e:GetHandler():GetLocation())
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
        and aux.NecroValleyFilter(Card.IsCanBeSpecialSummoned)(c,e,0,tp,false,false) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end
function s.revfilter(c,e,tp)
    return c:IsMonster() and s.family(c) and not c:IsCode(id)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_GRAVE)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.syncon(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    return ph==PHASE_MAIN1 or ph==PHASE_MAIN2 or ph==PHASE_BATTLE_START
        or ph==PHASE_BATTLE_STEP or ph==PHASE_BATTLE
end
function s.synfilter(c,mat)
    return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON) and c:IsSynchroSummonable(mat)
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e:GetHandler()) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.synop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,c)
    local tc=g:GetFirst()
    if tc then Duel.SynchroSummon(tp,tc,c) end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsLocation(LOCATION_GRAVE) and r&REASON_SYNCHRO==REASON_SYNCHRO
end
function s.searchfilter(c)
    return c:IsSpellTrap() and (s.mentions(c) or s.shooting(c)) and c:IsAbleToHand()
end
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
    local b1=Duel.IsPlayerCanDraw(tp,1)
    local b2=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.searchfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil)
    local b3=Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil)
    if chk==0 then return b1 or b2 or b3 end
    local opts,labels={},{}
    if b1 then opts[#opts+1]=aux.Stringid(id,4) labels[#labels+1]=1 end
    if b2 then opts[#opts+1]=aux.Stringid(id,5) labels[#labels+1]=2 end
    if b3 then opts[#opts+1]=aux.Stringid(id,6) labels[#labels+1]=3 end
    local sel=1
    if #opts>1 then sel=Duel.SelectOption(tp,table.unpack(opts))+1 end
    local choice=labels[sel]
    e:SetLabel(choice)
    if choice==1 then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
    elseif choice==2 then Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
    else Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD) end
end
function s.matop(e,tp,eg,ep,ev,re,r,rp)
    local choice=e:GetLabel()
    if choice==1 then
        Duel.Draw(tp,1,REASON_EFFECT)
    elseif choice==2 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.searchfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
        if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
    elseif choice==3 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
        if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
    end
end
