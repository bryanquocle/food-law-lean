/- 21 CFR 113.3 classification and Part 113 applicability. -/
import FoodLaw.Types

namespace FoodLaw

/-- 113.3(n). Strict inequalities: pH 4.60 is not low-acid; tomato at 4.69 is not; tomato at 4.70 is. -/
def isLowAcidFood (p : Product) : Bool :=
  !p.isAlcoholicBeverage &&
  decide (p.aw1000 > 850) &&
  decide (p.finishedEqPH100 > 460) &&
  !(p.isTomatoProduct && decide (p.finishedEqPH100 < 470))

/-- Not held under refrigeration through all of storage, distribution and retail.
    Interpretive proxy: commercial sterility (113.3(e)) is defined for
    "normal nonrefrigerated conditions of storage and distribution". -/
def isShelfStableNonRefrig (p : Product) : Bool :=
  !(p.storedRefrigerated && p.distributedRefrigerated && p.retailedRefrigerated)

/-- Part 113 scope: thermally processed low-acid food in a hermetically sealed container (113.3, 108.35). -/
def subjectToPart113 (p : Product) : Bool :=
  isLowAcidFood p && p.thermallyProcessed && p.hermeticallySealed && isShelfStableNonRefrig p

/-- The 4.60 < pH < 4.70 seam for tomato products between 114.3(a) and 113.3(n). -/
def inTomatoClassificationGap (p : Product) : Bool :=
  p.isTomatoProduct &&
  !p.isAlcoholicBeverage &&
  decide (p.baseNaturalPH100 > 460) &&
  decide (p.finishedEqPH100 > 460) &&
  decide (p.finishedEqPH100 < 470) &&
  decide (p.aw1000 > 850)

end FoodLaw
