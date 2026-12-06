-- Pendant of Finality Wish
local s,id=GetID()

local H={}
local DAWN=190019199
function H.recycle(c)
 if not c:IsMonster() then return false end
 if c:IsType(TYPE_FUSION|TYPE_RITUAL) then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckOrExtraAsCost()
end
function H.deck(c) return c:IsAbleToDeck() or c:IsAbleToExtra() end
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
function H.canadd(tp,f) return H.exists(tp,aux.NecroValleyFilter(H.handfilter(f)),LOCATION_GRAVE) end
function H.add(tp,f,opt)
 f=aux.NecroValleyFilter(H.handfilter(f)); if not H.exists(tp,f,LOCATION_GRAVE) then return false end
 if opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local g=H.select(tp,f,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g); return true end
 return false
end
function H.recost(tp,chk,f,n)
 f=H.andf(f,H.recycle)
 if chk==0 then return H.exists(tp,f,LOCATION_GRAVE,0,n) end
 local g=H.select(tp,f,LOCATION_GRAVE,0,n,n,HINTMSG_TODECK)
 return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)==n
end
function H.name(c,code,loc)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetCode(EFFECT_CHANGE_CODE); e:SetRange(loc); e:SetValue(code); c:RegisterEffect(e)
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
end
function H.ign(c,cat,cost,check,op) return H.register(c,EFFECT_TYPE_IGNITION,EVENT_FREE_CHAIN,cat,cost,check,op) end
function H.choice(tp,options)
 local labels,keys={},{}; for i,v in ipairs(options) do if v then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return 0 end; if #keys==1 then return keys[1] end
 return keys[Duel.SelectOption(tp,table.unpack(labels))+1]
end
function H.fusionpool(tp,gy)
 if gy then return Duel.GetMatchingGroup(aux.NecroValleyFilter(H.andf(Card.IsMonster,H.deck)),tp,LOCATION_GRAVE,0,nil) end
 return Duel.GetMatchingGroup(function(c) return c:IsMonster() and c:IsAbleToGrave() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end,tp,LOCATION_HAND|LOCATION_MZONE,0,nil)
end
function H.dawnfusion(c)
 if not c:IsType(TYPE_FUSION) then return false end
 if c:IsCode(190019818,190019819,190019825) then return true end
 if c.ListsMaterial and c:ListsMaterial(DAWN) then return true end
 local mt=c.__index
 if mt and type(mt.material)=="table" then for _,code in ipairs(mt.material) do if code==DAWN then return true end end end
 return false
end
function H.fuscheck(c,e,tp,mg)
 return H.dawnfusion(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP) and c:CheckFusionMaterial(mg,nil,tp)
end
function H.canfuse(e,tp,gy)
 return H.exists(tp,function(c) return H.fuscheck(c,e,tp,H.fusionpool(tp,gy)) end,LOCATION_EXTRA)
end
function H.fuse(e,tp,gy)
 local mg=H.fusionpool(tp,gy)
 local fg=Duel.GetMatchingGroup(H.fuscheck,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON); local fc=fg:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not mat or #mat==0 or Duel.GetLocationCountFromEx(tp,tp,mat,fc)<=0 then return end
 fc:SetMaterial(mat); local n=#mat; local moved
 if gy then moved=Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 else moved=Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION) end
 if moved==n and Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
-- Ritual selection uses a custom exact location/material pool. All materials are sent, not tributed.

function s.initial_effect(c)
    -- Level 0 support: allow the original Level in every location.
    do
        local level0=Effect.CreateEffect(c)
        level0:SetType(EFFECT_TYPE_SINGLE)
        level0:SetCode(EFFECT_ALLOW_NEGATIVE)
        level0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
        level0:SetValue(1)
        c:RegisterEffect(level0)
    end
 H.name(c,DAWN,LOCATION_GRAVE)
 local f=H.named(190019820,190019821)
 H.ign(c,CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON,function(e,tp,chk) return H.recost(tp,chk,Card.IsMonster,1) end,function(e,tp) return H.canadd(tp,f) or H.canfuse(e,tp,false) end,function(e,tp)
  local op=H.choice(tp,{H.canadd(tp,f),H.canfuse(e,tp,false)})
  if op==1 then H.add(tp,f,false) elseif op==2 then H.fuse(e,tp,false) end
 end)
end
