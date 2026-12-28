-- Eyes of O.T.E.S.
-- Custom Rush Duel | 190019168
local s,id=GetID()
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetDescription(aux.Stringid(id,9))
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_TOHAND|CATEGORY_TOGRAVE)
    e:SetCondition(s.con)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
-- The canonical OuTerverSe name ID comes from the existing O.T.E.S. script.
-- Also accept any card that registers a fixed GY name-changing effect to that ID.
-- For custom scripts using a dynamic callback, add their original IDs to this table.
local ORIGINAL=160022200
local OUTERVERSE={ [190019195]=true }
function s.outerverse(c)
    if c:GetOriginalCode()==ORIGINAL or OUTERVERSE[c:GetOriginalCode()] then return true end
    for _,ce in ipairs({c:GetOwnEffects()}) do
        if ce:GetCode()==EFFECT_CHANGE_CODE and (ce:GetRange()&LOCATION_GRAVE)~=0 and ce:GetValue()==ORIGINAL then return true end
    end
    return false
end
function s.con(e,tp) return Duel.GetFlagEffect(tp,id)==0 end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
    Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.hf(c) return c:IsMonster() and c:IsAbleToHand() and (c:IsRace(RACE_GALAXY|RACE_DRAGON) or c:GetLevel()==0 or c:IsLevel(1,9) or s.outerverse(c)) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
    local g=Duel.GetDecktopGroup(tp,5)
    Duel.ConfirmCards(tp,g)
    local h=g:Filter(s.hf,nil)
    local chosen=Group.CreateGroup()
    if #h>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local a=h:Select(tp,1,1,nil):GetFirst() chosen:AddCard(a)
        local b=h:Filter(function(c) return not c:IsCode(a:GetCode()) end,a)
        if #b>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) chosen:Merge(b:Select(tp,1,1,nil)) end
    end
    Duel.DisableShuffleCheck()
    if #chosen>0 then Duel.SendtoHand(chosen,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,chosen) g:Sub(chosen) end
    if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
