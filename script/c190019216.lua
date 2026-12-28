-- Harbinger of Cosmo Santari
-- Custom EDOPro Rush Duel card
-- ID: 190019216
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_HAND then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019216,slot))
 return e
end

function s.initial_effect(c)
    -- If you have a monster in your GY, you can Special Summon
    -- this card from your hand (no Tribute required).
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCondition(s.handspcon)
    c:RegisterEffect(e1)

    -- [Requirement] Shuffle 2 DARK monsters from your GY into the Deck.
    -- [Effect] Declare a Monster name, Special Summon a monster with
    -- that name from either GY, then protect both monsters through
    -- the end of your opponent's turn.
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON|CATEGORY_ANNOUNCE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetDescription(aux.Stringid(id,9))
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCost(s.cost)
    e2:SetTarget(s.target)
    e2:SetOperation(s.operation)
    c:RegisterEffect(e2)
end

function s.handspcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(Card.IsMonster,tp,LOCATION_GRAVE,0,1,nil)
end

function s.darkcostfilter(c)
    return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK)
        and c:IsAbleToDeckAsCost()
end

function s.revivefilter(c,e,tp,code)
    return c:IsMonster()
        and (not code or c:IsCode(code))
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Avoid activating when all possible revival targets would have to be
-- shuffled away to pay the requirement.
function s.canpay(e,tp)
    local dg=Duel.GetMatchingGroup(s.darkcostfilter,tp,LOCATION_GRAVE,0,nil)
    if #dg<2 then return false end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
    local rg=Duel.GetMatchingGroup(s.revivefilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
    if #rg==0 then return false end
    for tc in aux.Next(rg) do
        if not dg:IsContains(tc) or #dg>=3 then
            return true
        end
    end
    return false
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return s.canpay(e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.darkcostfilter,tp,LOCATION_GRAVE,0,2,2,nil)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.revivefilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end

    -- The announcement is a name declaration, not a GY-targeting effect.
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)
    local code=Duel.AnnounceCard(tp,TYPE_MONSTER,OPCODE_ISTYPE)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.revivefilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp,code)
    local tc=g:GetFirst()
    if not tc then return end

    if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
        -- Both gain protection only on a successful Special Summon.
        local c=e:GetHandler()
        if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) then
            s.grantprotection(c)
        end
        s.grantprotection(tc)
    end
end

function s.grantprotection(c)
    -- RESET_OPPO_TURN makes the protection expire on the *opponent's*
    -- End Phase. Standard reset events remove it if the card leaves
    -- the field or becomes face-down before then.
    local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN

    -- Cannot be destroyed by card effects.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e1:SetValue(1)
    e1:SetReset(reset)
    c:RegisterEffect(packProtectionHint(e1))

    -- Cannot be returned to the hand by card effects.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_CANNOT_TO_HAND)
    e2:SetValue(1)
    e2:SetReset(reset)
    c:RegisterEffect(packProtectionHint(e2))

    -- Cannot be returned to the Deck by card effects.
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_CANNOT_TO_DECK)
    e3:SetValue(1)
    e3:SetReset(reset)
    c:RegisterEffect(packProtectionHint(e3))
end
