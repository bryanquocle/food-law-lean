/- 21 CFR 114.3: acid, low-acid and acidified food definitions. -/
import FoodLaw.Types

namespace FoodLaw

/-- 114.3(a): "natural pH of 4.6 or below", read on the base food. -/
def isAcidFood (p : Product) : Bool :=
  decide (p.baseNaturalPH100 ≤ 460)

/-- 114.3(d), read on the finished equilibrium pH exactly as written. -/
def isLowAcidFood114d (p : Product) : Bool :=
  !p.isAlcoholicBeverage &&
  decide (p.aw1000 > 850) &&
  decide (p.finishedEqPH100 > 460) &&
  !(p.isTomatoProduct && decide (p.finishedEqPH100 < 470))

/-- The 114.3(b) exclusions that do not depend on which pH "low-acid" is read on. -/
def acidifiedExclusionsClear (p : Product) : Bool :=
  !p.isCarbonatedBeverage &&
  !p.isJamJellyPreserve &&
  !p.smallLowAcidWithNoSigPHShift &&
  !(p.storedRefrigerated && p.distributedRefrigerated && p.retailedRefrigerated)

/-- Literal reading: substitute 114.3(d) (finished pH) into 114.3(b). Provably empty. -/
def isAcidifiedLiteral (p : Product) : Bool :=
  isLowAcidFood114d p &&
  p.acidAdded &&
  decide (p.aw1000 > 850) &&
  decide (p.finishedEqPH100 ≤ 460) &&
  acidifiedExclusionsClear p

/-- "Low-acid" judged on the base food before acid is added. -/
def baseIsLowAcid (p : Product) : Bool :=
  !p.isAlcoholicBeverage &&
  decide (p.baseNaturalPH100 > 460) &&
  !(p.isTomatoProduct && decide (p.baseNaturalPH100 < 470))

/-- Operational reading of 114.3(b): base food is low-acid, acid is added,
    finished aw > 0.85 and finished pH ≤ 4.6, and no exclusion applies. -/
def isAcidifiedOperational (p : Product) : Bool :=
  baseIsLowAcid p &&
  p.acidAdded &&
  decide (p.aw1000 > 850) &&
  decide (p.finishedEqPH100 ≤ 460) &&
  acidifiedExclusionsClear p

def subjectToPart114 (p : Product) : Bool :=
  isAcidifiedOperational p

/-- True when the product meets every operational criterion except the open-textured
    114.3(b) "small amounts of low-acid food" exclusion, i.e. the outcome turns on that flag. -/
def reliesOnOpenTexturedExclusion (p : Product) : Bool :=
  p.smallLowAcidWithNoSigPHShift &&
  isAcidifiedOperational { p with smallLowAcidWithNoSigPHShift := false }

end FoodLaw
