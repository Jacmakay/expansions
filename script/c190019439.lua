-- Arise Heart Samasara The Servitor of Time / DARK Level 4 Warrior/Fusion
-- [REQUIREMENT] Opponent has 4+ cards in GY.
-- Continuous: cannot be destroyed by card effects; opposing monsters destroyed
-- by battle/card effects go to bottom of owner Deck rather than GY.


local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019439,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 -- Fusion Materials: 2 Level 4 Warriors with 1500 (current) ATK.
 Fusion.AddProcFunRep(c,s.matfilter,2,true)
 -- Contact Fusion by shuffling two eligible face-up monsters into your Deck.
 Fusion.AddContactProc(c,s.contactfilter,s.contactop,nil,nil,SUMMON_TYPE_FUSION,nil)
 
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e1:SetCondition(s.condition)
 e1:SetValue(1)
 c:RegisterEffect(packProtectionHint(e1))
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_TO_GRAVE_REDIRECT)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTargetRange(0,LOCATION_MZONE)
 e2:SetCondition(s.condition)
 e2:SetTarget(s.redirect)
 e2:SetValue(LOCATION_DECK)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_TO_DECK)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCondition(s.condition)
 e3:SetOperation(s.bottomop)
 c:RegisterEffect(e3)

end
function s.matfilter(c,fc,sumtype,tp)
 return c:IsMonster() and c:IsRace(RACE_WARRIOR) and c:IsLevel(4) and c:IsAttack(1500)
end
function s.contactmat(c)
 return c:IsFaceup() and s.matfilter(c) and c:IsAbleToDeckOrExtraAsCost()
end
function s.contactfilter(tp)
 return Duel.GetMatchingGroup(s.contactmat,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end


function s.condition(e)
 return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_GRAVE)>=4
end
function s.redirect(e,c)
 return c:IsMonster() and c:IsReason(REASON_DESTROY)
end
function s.bottomop(e,tp,eg,ep,ev,re,r,rp)
 for tc in aux.Next(eg) do
  if tc:IsLocation(LOCATION_DECK) and tc:IsPreviousLocation(LOCATION_MZONE)
    and tc:IsPreviousControler(1-tp) and tc:IsReason(REASON_DESTROY) then
   Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
  end
 end
end
