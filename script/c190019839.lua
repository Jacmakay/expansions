-- Enclose, Murcielago
local s,id=GetID()
local function ownmaterial(c,e,tp)
 return c:IsControler(tp) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE))
end
function s.initial_effect(c)
 local e=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=s.ritfilter,location=LOCATION_EXTRA,matfilter=ownmaterial,stage2=s.bonus})
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DRAW)
 c:RegisterEffect(e)
end
function s.ritfilter(c) return c:IsCode(190019832) end
function s.bonus(mat,e,tp,eg,ep,ev,re,r,rp,tc)
 if tc:IsLocation(LOCATION_MZONE) and mat:IsExists(Card.IsCode,1,nil,190019831) then
  Duel.Draw(tp,1,REASON_EFFECT)
 end
end
s.listed_names={190019831,190019832}
