-- Stardust Liberation
-- Dawn of Destruction Zero | TCG/OCG custom | 190019705
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_names={44508094}
s.listed_series={0xa3,SET_SHOOTING}
function s.initial_effect(c)
    aux.GlobalCheck(s,function()
        local ge=Effect.CreateEffect(c)
        ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge:SetCode(EVENT_SPSUMMON_SUCCESS)
        ge:SetOperation(s.logsum)
        Duel.RegisterEffect(ge,0)
    end)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_ACTIVATE)
    a:SetCode(EVENT_FREE_CHAIN)
    a:SetCountLimit(1,id)
    a:SetTarget(s.thtg)
    a:SetOperation(s.thop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_TOHAND)
    b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
    b:SetCode(EVENT_PHASE|PHASE_END)
    b:SetRange(LOCATION_GRAVE)
    b:SetCountLimit(1,{id,1})
    b:SetCondition(s.reccon)
    b:SetTarget(s.rectg)
    b:SetOperation(s.recop)
    c:RegisterEffect(b)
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

function s.logsum(e,tp,eg,ep,ev,re,r,rp)
    for tc in aux.Next(eg) do
        if tc:IsSummonType(SUMMON_TYPE_SYNCHRO) or tc:IsSummonType(SUMMON_TYPE_FUSION) then
            local p=tc:GetSummonPlayer()
            if p==0 or p==1 then
                if Duel.GetFlagEffect(p,id)==0 then Duel.RegisterFlagEffect(p,id,RESET_PHASE|PHASE_END,0,1) end
            end
        end
    end
end
function s.thfilter(c)
    return not c:IsCode(id) and (s.family(c) or s.mentions(c)) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
    local tc=g:GetFirst()
    if not tc or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end
    if not tc:IsLocation(LOCATION_HAND) or not tc:IsControler(tp) then return end
    Duel.ConfirmCards(1-tp,Group.FromCards(tc))
    if tc:IsMonster() and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
        and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
        Duel.BreakEffect()
        Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
    end
end
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFlagEffect(tp,id)>0
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToHand() end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and aux.NecroValleyFilter(Card.IsAbleToHand)(c) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end
