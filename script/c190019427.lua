-- Yoko The Servitor of Fear (190019427)
-- DARK / Spellcaster / Level 10 / 2800 ATK / 2000 DEF
-- May be Normal Summoned by Tributing only 1 of your Set monsters.
-- [REQUIREMENT] Send 1 Set card you control to the GY.
-- [EFFECT] Set 1 monster the opponent controls; then shuffle 1 of their
-- remaining face-up monsters into its owner's Deck.
local s,id=GetID()
function s.initial_effect(c)
    -- Alternative Normal Summon procedure (ordinary two-Tribute summon remains legal).
    local e0=Effect.CreateEffect(c)
    e0:SetDescription(aux.Stringid(id,0))
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e0:SetCode(EFFECT_SUMMON_PROC)
    e0:SetCondition(s.ntcon)
    e0:SetOperation(s.ntop)
    c:RegisterEffect(e0)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOGRAVE|CATEGORY_POSITION|CATEGORY_TODECK)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.setmonster(c) return c:IsFacedown() and c:IsMonster() and c:IsReleasable() end
function s.ntcon(e,c,minc)
    if c==nil then return true end
    local tp=c:GetControler()
    return (not minc or minc<=1)
        and Duel.IsExistingMatchingCard(s.setmonster,tp,LOCATION_MZONE,0,1,nil)
end
function s.ntop(e,tp,eg,ep,ev,re,r,rp,c)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local g=Duel.SelectMatchingCard(tp,s.setmonster,tp,LOCATION_MZONE,0,1,1,nil)
    if #g>0 then Duel.Release(g,REASON_SUMMON+REASON_MATERIAL) end
end
function s.setcard(c) return c:IsFacedown() and c:IsAbleToGraveAsCost() end
function s.setop(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.faceupdeck(c) return c:IsFaceup() and c:IsAbleToDeck() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.setcard,tp,LOCATION_ONFIELD,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.setcard,tp,LOCATION_ONFIELD,0,1,1,nil)
    if #g>0 then Duel.SendtoGrave(g,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.setop,tp,0,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,1-tp,LOCATION_MZONE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
    local g=Duel.SelectMatchingCard(tp,s.setop,tp,0,LOCATION_MZONE,1,1,nil)
    if #g==0 or Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)==0 then return end
    if Duel.IsExistingMatchingCard(s.faceupdeck,tp,0,LOCATION_MZONE,1,nil) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
        local sg=Duel.SelectMatchingCard(tp,s.faceupdeck,tp,0,LOCATION_MZONE,1,1,nil)
        if #sg>0 then Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
    end
end
