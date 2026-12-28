-- Harbinger of Fortune Cielo
-- Custom EDOPro Rush Duel card
-- ID: 190019217
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_SEND_REPLACE then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019217,slot))
 return e
end

function s.initial_effect(c)
    -- If you have a Level 7 monster in your GY, you may Normal Summon
    -- this Level 11 monster without Tributing.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetCode(EFFECT_SUMMON_PROC)
    e1:SetCondition(s.ntcon)
    c:RegisterEffect(e1)

    -- [Requirement] Shuffle 1 Level 7 monster from your GY into the Deck.
    -- [Effect] Draw 1 card, then this card gains 700 ATK and protection
    -- through the end of your opponent's next turn. If the drawn card
    -- is a Level 7 monster, you may draw 1 additional card.
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TODECK|CATEGORY_DRAW|CATEGORY_ATKCHANGE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetDescription(aux.Stringid(id,9))
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCost(s.drcost)
    e2:SetTarget(s.drtg)
    e2:SetOperation(s.drop)
    c:RegisterEffect(e2)
end

function s.lv7filter(c)
    return c:IsMonster() and c:IsLevel(7)
end

function s.ntcon(e,c,minc)
    if c==nil then return true end
    local tp=c:GetControler()
    return minc==0
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.lv7filter,tp,LOCATION_GRAVE,0,1,nil)
end

function s.costfilter(c)
    return s.lv7filter(c) and c:IsAbleToDeckAsCost()
end

function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
    -- Make sure the returned card is shuffled before drawing from the Deck.
    Duel.ShuffleDeck(tp)
end

function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.drop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
    -- Capture immediately: subsequent draws would overwrite this result.
    local drawn=Duel.GetOperatedGroup()
    local drew_lv7=drawn:IsExists(s.lv7filter,1,nil)

    local c=e:GetHandler()
    if c:IsFaceup() and c:IsRelateToEffect(e) then
        s.applyprotection(c)
    end

    -- The Level 7 card must be revealed to verify the optional draw.
    if drew_lv7 then
        Duel.ConfirmCards(1-tp,drawn)
        if Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
            Duel.BreakEffect()
            Duel.Draw(tp,1,REASON_EFFECT)
        end
        Duel.ShuffleHand(tp)
    end
end

function s.applyprotection(c)
    -- RESET_OPPO_TURN: expires at the end of the opponent's turn, not
    -- your own End Phase; standard resets stop it on leaving the field
    -- or turning face-down.
    local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN

    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(700)
    e1:SetReset(reset)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e2:SetValue(1)
    e2:SetReset(reset)
    c:RegisterEffect(packProtectionHint(e2))

    -- Prevent only effect-driven returns. A blanket CANNOT_TO_DECK
    -- also fails IsAbleToDeckAsCost during Contact Fusion selection.
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EFFECT_SEND_REPLACE)
    e3:SetTarget(s.preventreturn)
    e3:SetReset(reset)
    c:RegisterEffect(packProtectionHint(e3))
end

function s.preventreturn(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
            and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST)
            and (c:GetDestination() & (LOCATION_HAND|LOCATION_DECK))~=0
    end
    return true
end
