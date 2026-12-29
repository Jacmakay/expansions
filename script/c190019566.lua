--Encounter: Let the Experiment Begin!
local s,id=GetID()
function s.initial_effect(c)
 local e=Fusion.CreateSummonEff(c,nil,s.mat,s.extra,Fusion.ShuffleMaterial,nil,s.after)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.mat(c)
 return c:IsLocation(LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE) and c:IsMonster() and c:IsAbleToDeck()
end
function s.extra(e,tp,mg)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mat),tp,LOCATION_GRAVE,0,nil),s.distinct
end
--Called on partial groups as well as the final set.
function s.distinct(tp,sg,fc)
 local used=0
 for c in aux.Next(sg) do
  local race=c:GetRace()
  if (used & race)~=0 then return false end
  used=used|race
 end
 return true
end
function s.after(e,tc,tp,mat,stage)
 if stage~=1 or not tc:IsSummonType(SUMMON_TYPE_FUSION) then return end
 Duel.BreakEffect()
 local atk=tc:GetAttack()
 Duel.Draw(tp,1,REASON_EFFECT)
 if atk>0 then Duel.Damage(tp,atk,REASON_EFFECT) end
end
