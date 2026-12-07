--Perfect Dragonic Requiem Technique: Star Dragon Chop
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local DRAGIAS=160302001
s.listed_names={DRAGIAS}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.filter(c)
    return c:IsFaceup() and c:IsCode(DRAGIAS)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.DiscardDeck(tp,3,REASON_COST)~=3 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
    local tc=g:GetFirst()
    if not tc then return end
    Duel.HintSelection(g)
    local a=Effect.CreateEffect(e:GetHandler())
    a:SetType(EFFECT_TYPE_SINGLE)
    a:SetCode(EFFECT_UPDATE_ATTACK)
    a:SetValue(2000)
    a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
    tc:RegisterEffect(a)
    local b=a:Clone()
    b:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
    b:SetValue(2)
    tc:RegisterEffect(b)
    local p=a:Clone()
    p:SetCode(EFFECT_PIERCE)
    p:SetValue(1)
    tc:RegisterEffect(p)
end
