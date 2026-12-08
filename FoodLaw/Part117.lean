/- 21 CFR 117.3, 117.5(a)-(f),(i)-(k) and 117.201. 117.5(g),(h) and 117.7/117.206 are out of scope (v2). -/
import FoodLaw.Types
import FoodLaw.Part113

namespace FoodLaw

/-! ### 117.3 size and qualification -/

def isVerySmallBusiness (f : Facility) (t : CalendarThresholds) : Bool :=
  decide (f.avg3YrFoodSalesAndValueUSD < t.verySmallBusinessLimitUSD)

def isQualifiedFacility (f : Facility) (t : CalendarThresholds) : Bool :=
  isVerySmallBusiness f t ||
  (f.majoritySalesToQualifiedEndUsers &&
    decide (f.avg3YrTotalFoodSalesUSD < t.qualifiedEndUserSalesLimitUSD))

/-- Farm, or an activity of a farm mixed-type facility that falls within the farm definition. -/
def farmActivity (f : Facility) : Bool :=
  f.isFarm || (f.isFarmMixedType && f.activityWithinFarmDef)

/-! ### Subpart B (CGMP) and 117.5(k) -/

def subpartBExempt117_5k (f : Facility) : Bool :=
  (f.isFarm ||
   f.fishingVesselNotRegistered ||
   f.solelyHoldingOrTransportingRAC ||
   (f.isFarmMixedType && f.activityWithinFarmDef) ||
   f.solelyNutHullingShellingDrying) &&
  !f.farmDryingProduce112

/-- Qualified facility status (117.5(a)) does not touch Subpart B. -/
def subpartBApplies (f : Facility) : Bool :=
  !subpartBExempt117_5k f

/-! ### Subparts C and G -/

def subpartCGInScope (f : Facility) : Bool :=
  f.requiredToRegisterSec415 && !farmActivity f

def qualifiedExemption117_5a (f : Facility) (t : CalendarThresholds) : Bool :=
  isQualifiedFacility f t && !f.qualifiedExemptionWithdrawnSubpartE

/-- 117.5(d)(1)-(2): microbiological hazards regulated under Part 113 only. -/
def part113Exemption117_5d (p : Product) (f : Facility) (h : HazardClass) : Bool :=
  subjectToPart113 p && f.inComplianceWithPart113 && h.isMicro

/-- Every 117.5 exemption from Subparts C and G other than (d). There is no Part 114 branch. -/
def otherCGExemptions (f : Facility) (t : CalendarThresholds) : Bool :=
  qualifiedExemption117_5a f t ||   -- (a)
  f.inComplianceWithPart123 ||      -- (b)
  f.inComplianceWithPart120 ||      -- (c)
  f.inComplianceWithPart111And761 || -- (e)
  f.subjectToProduceSafety419 ||    -- (f)
  f.alcoholFacilityTTBAnd415 ||     -- (i)
  f.solelyRawAgNonProduceStorage    -- (j)

def subpartCAndGExempt (p : Product) (f : Facility) (t : CalendarThresholds) (h : HazardClass) : Bool :=
  otherCGExemptions f t || part113Exemption117_5d p f h

def subpartCAndGApplies (p : Product) (f : Facility) (t : CalendarThresholds) (h : HazardClass) : Bool :=
  subpartCGInScope f && !subpartCAndGExempt p f t h

/-! ### Subpart D: 117.201 -/

def sec117201Applies (f : Facility) (t : CalendarThresholds) : Bool :=
  subpartCGInScope f && qualifiedExemption117_5a f t

/-- Attestations under 117.201(a)(1) and (a)(2)(i) or (ii), submitted on Form FDA 3942a. -/
def sec117201AttestationApplies (f : Facility) (t : CalendarThresholds) : Bool :=
  sec117201Applies f t

end FoodLaw
