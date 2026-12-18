-- Stardust Dragon Lord of Zero Ascension
-- Dawn of Destruction Zero | TCG/OCG custom | 190019708
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_names={44508094}
s.listed_series={0xa3,SET_SHOOTING}
function s.initial_effect(c)
    local z=Effect.CreateEffect(c)
    z:SetType(EFFECT_TYPE_SINGLE)
    z:SetCode(EFFECT_ALLOW_NEGATIVE)
    z:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
    z:SetRange(LOCATION_GRAVE)
    z:SetValue(1)
    c:RegisterEffect(z)
    local z2=z:Clone()
    z2:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    z2:SetValue(0)
    c:RegisterEffect(z2)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_QUICK_O)
    a:SetCode(EVENT_FREE_CHAIN)
    a:SetRange(LOCATION_HAND|LOCATION_GRAVE)
    a:SetCountLimit(1,id)
    a:SetCost(s.cost)
    a:SetTarget(s.sptg)
    a:SetOperation(s.spop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_DESTROY|CATEGORY_TOHAND|CATEGORY_SEARCH)
    b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    b:SetProperty(EFFECT_FLAG_DELAY)
    b:SetCode(EVENT_BE_MATERIAL)
    b:SetCountLimit(1,{id,1})
    b:SetCondition(s.matcon)
    b:SetTarget(s.mattg)
    b:SetOperation(s.matop)
    c:RegisterEffect(b)
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.recycle(c)
    return c:IsMonster() and (c:IsSetCard(0xa3) or s.shooting(c))
        and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToDeckAsCost()
        and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,c) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,c)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and aux.NecroValleyFilter(Card.IsCanBeSpecialSummoned)(e:GetHandler(),e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,e:GetHandler():GetLocation())
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
        or not aux.NecroValleyFilter(Card.IsCanBeSpecialSummoned)(c,e,0,tp,false,false) then return end
    if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and c:IsFaceup() then
        local lv=Duel.AnnounceNumber(tp,2,4,6,8)
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CHANGE_LEVEL)
        e1:SetValue(lv)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        c:RegisterEffect(e1)
    end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local rc=c:GetReasonCard()
    return c:IsLocation(LOCATION_GRAVE) and r&(REASON_SYNCHRO|REASON_FUSION)~=0
        and rc and rc:IsRace(RACE_DRAGON)
end
function s.search(c)
    return (s.shooting(c) or c:ListsCode(44508094)) and c:IsAbleToHand()
end
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
    local d=Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil)
    local h=Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil)
    if chk==0 then return d or h end
    local opt
    if d and h then opt=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))+1
    elseif d then opt=1 else opt=2 end
    e:SetLabel(opt)
    if opt==1 then Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
    else Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end
end
function s.matop(e,tp,eg,ep,ev,re,r,rp)
    if e:GetLabel()==1 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
        if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
    else
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
    end
end
